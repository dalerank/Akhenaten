#include "font.h"

#include "core/encoding/trad_chinese.h"
#include "core/log.h"
#include "core/memory_manager.h"
#include "image.h"
#include "js/js_register.h"
#include "graphics/imagepak_holder.h"
#include "graphics/render_device.h"
#include "content/atlas_packer.h"
#include "core/vfs/vfs.h"
#include "game/game_config.h"
#include "core/frame_hooks.h"
#include "platform/platform.h"
#include "window/autoconfig_window.h"
#include "core/app_module.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "SDL_surface.h"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <set>
#include <string>
#include <vector>

static void font_atlas_refresh();

void ANK_REGISTER_CONFIG_ITERATOR(config_load_external_fonts) {
    font_atlas_refresh();
}

const e_font_tokens_t ANK_CONFIG_ENUM(e_font_tokens);

void game_language::decode_symbols(font_utf8_symbols_t& out) const {
    if (symbols.empty()) {
        return;
    }

    // CJK packs carry a few thousand codepoints in the symbols list; the original 1024
    // capacity silently overflowed svector and corrupted the stack (crash on load).
    svector<bstring32, 8192> data_str;
    string_to_array_t(data_str, symbols.c_str(), ',');

    svector<uint64_t, 8192> data;
    for (const auto& x : data_str) {
        char sym[8] = {0};
        memcpy(sym, (uint32_t*)x.c_str(), 4);
        data.push_back(*(uint64_t*)sym);
    }

    for (const auto& sym : data) {
        uint8_t symbol_len = strlen((pcstr)&sym);
        uint32_t symdec = 0;
        switch (symbol_len) {
        case 1: // single byte
            symdec = *(uint8_t*)&sym;
            break;
        case 2: { // two bytes - UTF-8 decoding for 2-byte sequences
            uint8_t* symdata = (uint8_t*)&sym;
            symdec = ((symdata[0] & 0x1F) << 6) | (symdata[1] & 0x3F);
        } break;
        case 3: { // three bytes (most common for non-ASCII)
            // UTF-8 decoding for 3-byte sequences
            uint8_t* symdata = (uint8_t*)&sym;
            symdec = ((symdata[0] & 0x0F) << 12) | ((symdata[1] & 0x3F) << 6) | (symdata[2] & 0x3F);
        } break;
        case 4: { // four bytes - UTF-8 decoding for 4-byte sequences
            uint8_t* symdata = (uint8_t*)&sym;
            symdec = ((symdata[0] & 0x07) << 18) | ((symdata[1] & 0x3F) << 12) | ((symdata[2] & 0x3F) << 6)
                     | (symdata[3] & 0x3F);
        } break;
        default:
            return;
        }
        out.push_back(symdec);
    }
}

static int image_y_offset_default(const uint8_t *c, int image_height, int line_height);

uint32_t base_color_for_font(e_font font) {
    // Defined above g_font_data, so go through the accessor instead of the variable.
    if (font_use_shared_rasters()) {
        // Glyphs are baked white and every style keeps its own colour in the definition.
        const font_definition* def = font_definition_for(font);
        return (def && def->color) ? def->color : COLOR_MASK_NONE;
    }

    if (font == FONT_SMALL_PLAIN || font == FONT_SMALL_OUTLINED || font == FONT_SMALL_SHADED)
        return COLOR_FONT_PLAIN;
    return COLOR_MASK_NONE;
}

static const int CHAR_TO_FONT_IMAGE_DEFAULT[] = {
  0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x00, 0x01, 0x01, 0x01, 0x00,
  0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x3F, 0x40, 0x00, 0x00, 0x41,
  0x00, 0x4A, 0x43, 0x44, 0x42, 0x46, 0x4E, 0x45, 0x4F, 0x4D, 0x3E, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3A, 0x3B, 0x3C,
  0x3D, 0x48, 0x49, 0x00, 0x47, 0x00, 0x4B, 0x00, 0x1B, 0x1C, 0x1D, 0x1E, 0x1F, 0x20, 0x21, 0x22, 0x23, 0x24, 0x25,
  0x26, 0x27, 0x28, 0x29, 0x2A, 0x2B, 0x2C, 0x2D, 0x2E, 0x2F, 0x30, 0x31, 0x32, 0x33, 0x34, 0x00, 0x00, 0x00, 0x00,
  0x50, 0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x0F, 0x10, 0x11,
  0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x1A, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  0x00, 0x00, 0x00, 0x81, 0x00, 0x00, 0x00, 0x6E, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  0x00, 0x00, 0x00, 0x00, 0x6F, 0x00, 0x00, 0x00, 0x00, 0x7F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  0x00, 0x00, 0x00, 0x00, 0x00, 0x82, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  0x00, 0x80, 0x72, 0x70, 0x71, 0x71, 0x69, 0x83, 0x6D, 0x65, 0x74, 0x6A, 0x73, 0x73, 0x77, 0x75, 0x76, 0x76, 0x00,
  0x6C, 0x7A, 0x78, 0x79, 0x79, 0x7B, 0x00, 0x84, 0x7E, 0x7C, 0x7D, 0x6B, 0x33, 0x00, 0x68, 0x53, 0x52, 0x54, 0x51,
  0x51, 0x85, 0x67, 0x65, 0x57, 0x56, 0x58, 0x55, 0x5B, 0x5A, 0x5C, 0x59, 0x00, 0x66, 0x5F, 0x5E, 0x60, 0x60, 0x5D,
  0x00, 0x86, 0x63, 0x62, 0x64, 0x61, 0x19, 0x00, 0x19,
};

static const std::array<font_definition, FONT_TYPES_MAX> DEFINITIONS_DEFAULT = { {
     {FONT_SMALL_PLAIN, 0, 0, 6, 1, 11, image_y_offset_default},
     {FONT_NORMAL_BLACK_ON_LIGHT, 134, 0, 6, 0, 11, image_y_offset_default},
     {FONT_NORMAL_WHITE_ON_DARK, 268, 0, 6, 0, 11, image_y_offset_default},
     {FONT_NORMAL_YELLOW, 402, 0, 6, 0, 11, image_y_offset_default},
     {FONT_NORMAL_BLUE, 536, 0, 8, 1, 11, image_y_offset_default},
     {FONT_LARGE_BLACK_ON_LIGHT, 670, 0, 8, 0, 23, image_y_offset_default},
     {FONT_LARGE_BLACK_ON_DARK, 804, 0, 8, 0, 23, image_y_offset_default},
     {FONT_SMALL_OUTLINED, 938, 0, 2, -1, 11, image_y_offset_default},
     {FONT_NORMAL_BLACK_ON_DARK, 1072, 0, 6, 0, 11, image_y_offset_default},
     {FONT_SMALL_SHADED, 1206, 0, 6, 2, 11, image_y_offset_default},
     // Main-menu buttons: image_offset 134 = original NORMAL bitmap; non-EN gets an 18px TTF.
     {FONT_MENU_BLACK_ON_LIGHT, 134, 0, 6, 0, 14, image_y_offset_default}
} };

enum E_MULTIBYTE {
    MULTIBYTE_NONE = 0,
    MULTIBYTE_TRADITIONAL_CHINESE = 1,
    MULTIBYTE_SIMPLIFIED_CHINESE = 2,
    MULTIBYTE_KOREAN = 3,
};

struct font_data_t {
    const int* font_mapping = CHAR_TO_FONT_IMAGE_DEFAULT;
    std::array<font_definition, FONT_TYPES_MAX> font_definitions = DEFINITIONS_DEFAULT;
    font_mbsybols_t mbsymbols;
    std::set<uint32_t> missing_glyphs;
    bool use_utf_font = false;
    bool force_utf_font = false; // set when Pharaoh_Fonts.sg3 is unavailable
    bool needs_regeneration = false;
    bool use_internal_only = false;
    // True when the active localization reuses glyph atlases across styles
    // (font_config::raster_of). Glyphs are then baked white and tinted per style.
    bool use_shared_rasters = false;
    fn_fill_font_packer_t fill_font_packer = nullptr;
    std::string atlas_key;
    const imagepak* atlas_pak = nullptr;
    uint32_t atlas_entries = 0;
};

font_data_t g_font_data;

font_options_t& font_options() {
    static font_options_t instance;
    return instance;
}

bool font_use_utf() {
    return g_font_data.use_utf_font;
}

bool font_use_shared_rasters() {
    return g_font_data.use_shared_rasters;
}

static int image_y_offset_default(const uint8_t *c, int image_height, int line_height) {
    int offset = image_height - line_height;
    if (offset < 0) {
        offset = 0;
    }

    // UTF-8 lead bytes of Latin-1 letters (U+0080..U+00FF) sit on the same baseline as ASCII in the bitmap font.
    const bool latin1_lead = (*c == 0xC2 || *c == 0xC3);
    if ((*c < 0x80 || *c == 0xE7 || latin1_lead) && !g_font_data.use_utf_font) {
        offset = 0;
    }

    if ((*c > 0x80 && !latin1_lead) || g_font_data.use_utf_font) {
        offset = -line_height;
    }

    return offset;
}

static uint32_t utf8_decode(const uint8_t* str, int* out_bytes) {
    *out_bytes = 1;
    int length = 0;
    uint32_t code = 0;
    if (str[0] < 0x80) {
        return str[0];
    } else if ((str[0] & 0xE0) == 0xC0) {
        length = 2;
        code = str[0] & 0x1F;
    } else if ((str[0] & 0xF0) == 0xE0) {
        length = 3;
        code = str[0] & 0x0F;
    } else if ((str[0] & 0xF8) == 0xF0) {
        length = 4;
        code = str[0] & 0x07;
    } else {
        return 0xFFFD;
    }

    for (int i = 1; i < length; ++i) {
        if ((str[i] & 0xC0) != 0x80) {
            return 0xFFFD;
        }
        code = (code << 6) | (str[i] & 0x3F);
    }

    *out_bytes = length;
    return code;
}

const font_definition* font_definition_for(e_font font) {
    auto& data = g_font_data;
    if (font < 0 || font >= FONT_TYPES_MAX) {
        font = FONT_NORMAL_BLACK_ON_LIGHT;
    }
    return &data.font_definitions[font];
}

font_definition *font_definition_ref(e_font font) {
    auto &data = g_font_data;
    if (font < 0 || font >= FONT_TYPES_MAX) {
        font = FONT_NORMAL_BLACK_ON_LIGHT;
    }
    return &data.font_definitions[font];
}

bool font_can_display(const uint8_t* character) {
    auto& data = g_font_data;
    int dummy;
    const auto glyph = font_letter_id(&data.font_definitions[FONT_NORMAL_BLACK_ON_LIGHT], character, &dummy);
    return glyph.imagid >= 0;
}

bool font_has_letter(const font_definition *def, const uint8_t *str) {
    auto &data = g_font_data;
    const auto &mbmap = data.mbsymbols[def->font];
    int num_bytes = 0;
    const uint32_t code = utf8_decode(str, &num_bytes);
    auto it = mbmap.find(code);
    if (it != mbmap.end()) {
        return true;
    }
    return (!data.use_utf_font && code < 256 && data.font_mapping[code] != 0);
}

font_glyph font_letter_id(const font_definition* def, const uint8_t* str, int* num_bytes) {
    auto& data = g_font_data;

    if (data.use_internal_only || data.use_utf_font) {
        const auto &mbmap = data.mbsymbols[def->font];
        const uint32_t code = utf8_decode(str, num_bytes);
        auto it = mbmap.find(code);
        if (it != mbmap.end()) {
            return it->second;
        }

        font_add_missing_glyph(code);
        return { 0xffffffff, -1 };
    } else if (*str >= 0x80) {
        const uint32_t code = utf8_decode(str, num_bytes);
        if (code < 256 && data.font_mapping[code]) {
            font_glyph r;
            r.code = code;
            r.imagid = data.font_mapping[code] + def->image_offset - 1;
            return r;
        }

        font_add_missing_glyph(code);
    } else {
        *num_bytes = 1;
        if (!data.font_mapping[*str]) {
            return { 0xffffffff, -1 };
        }

        font_glyph r;
        r.code = *str;
        r.imagid = data.font_mapping[*str] + def->image_offset - 1;

        return r;
    }

    return { 0xffffffff, -1 };
}

void font_set_letter_id(e_font font, uint32_t character, int imgid, vec2i bearing) {
    auto &data = g_font_data;
    auto &mbmap = data.mbsymbols[font];
    mbmap[character] = { character, imgid, bearing };
}

const font_mbsybols_t &font_get_symbols() {
    return g_font_data.mbsymbols;
}

static game_language font_language() {
    xstring locale_short = localization().current_language().lang;
    if (!locale_short) {
        locale_short = "en";
    }

    for (const auto& l : localization().languages()) {
        if (l.lang == locale_short) {
            return l;
        }
    }
    return {};
}

static std::string font_atlas_key(const game_language& lang) {
    auto str = [](const xstring& s) { return std::string(s.c_str() ? s.c_str() : ""); };
    std::string key = str(lang.lang) + '\n' + str(lang.font) + '\n' + str(lang.symbols) + '\n'
                      + str(font_options().custom_font) + '\n';
    key += lang.is_bitmap_font ? '1' : '0';
    key += g_font_data.force_utf_font ? '1' : '0';
    key += g_font_data.use_internal_only ? '1' : '0';
    for (const auto& cfg : lang.font_configs) {
        char row[128];
        snprintf(row, sizeof(row), "\n%d %08x %d %d %d %d %d %d %d", (int)cfg.type, cfg.color, (int)cfg.bold,
          (int)cfg.shadow_offset, (int)cfg.size, (int)cfg.line_height, (int)cfg.letter_spacing, (int)cfg.shared_raster,
          (int)cfg.raster_of);
        key += row;
    }
    return key;
}

static void font_atlas_refresh() {
    const auto& font_pack = *images().slot(PACK_CUSTOM_FONT);
    const bool atlas_built = font_pack.handle && font_pack.handle == g_font_data.atlas_pak
                             && font_pack.entries_num == g_font_data.atlas_entries;
    if (atlas_built && !g_font_data.needs_regeneration && g_font_data.atlas_key == font_atlas_key(font_language())) {
        return;
    }
    font_atlas_regenerate();
}

void font_atlas_regenerate() {
    image_packer font_packer;
    auto& font_pack = *images().slot(PACK_CUSTOM_FONT);

    if (!font_pack.handle) {
        return;
    }

#ifdef __EMSCRIPTEN__
    // On Emscripten do not load custom TTF fonts; use built-in Pharaoh_Fonts only
    g_font_data.use_utf_font = false;
    g_font_data.needs_regeneration = false;
    return;
#endif

    game_language lang_font = font_language();
    std::string atlas_key = font_atlas_key(lang_font);

    vfs::path symbols_font = lang_font.font.c_str();
    const font_configs_t& font_configs = lang_font.font_configs;
    const bool uses_bitmap_font = lang_font.is_bitmap_font;
    font_utf8_symbols_t utf8_symbols;
    lang_font.decode_symbols(utf8_symbols);

    g_font_data.use_utf_font = !uses_bitmap_font || g_font_data.force_utf_font;
    if (!font_options().custom_font.empty() && !g_font_data.use_utf_font) {
        g_font_data.use_utf_font = true;
    }

    // CJK packs reuse one rasterised atlas across several styles: PACK_CUSTOM_FONT owns only
    // 6500 image ids, so 11 styles x N ideographs never fits. Count the styles that really
    // rasterise; the rest are aliased onto them and tinted at draw time.
    g_font_data.use_shared_rasters = false;
    for (const auto& cfg : font_configs) {
        if (g_font_data.use_utf_font && cfg.shared_raster) {
            g_font_data.use_shared_rasters = true;
            break;
        }
    }

    int raster_styles = 0;
    for (const auto& cfg : font_configs) {
        if (!g_font_data.use_shared_rasters || !cfg.shared_raster) {
            ++raster_styles;
        }
    }
    if (raster_styles == 0) {
        raster_styles = 1;
    }

    // Reset before applying font_configs so a previous session's tweaks never leak into an EN run.
    g_font_data.font_definitions = DEFINITIONS_DEFAULT;

    for (const auto& cfg : font_configs) {
        font_definition* def = font_definition_ref(cfg.type);
        def->line_height = cfg.line_height;
        def->letter_spacing = cfg.letter_spacing;
        def->color = cfg.color;
    }

    // Add basic latin characters (ASCII 32-126) to ensure they are always generated from the TTF font
    // This ensures visual consistency between latin and UTF-8 characters
    for (uint32_t codepoint = 0; codepoint <= 126; ++codepoint) {
        utf8_symbols.push_back(codepoint);
    }

    // Add missing glyphs to the list
    for (uint32_t missing_codepoint : g_font_data.missing_glyphs) {
        utf8_symbols.push_back(missing_codepoint);
    }

    std::sort(utf8_symbols.begin(), utf8_symbols.end());
    utf8_symbols.erase(std::unique(utf8_symbols.begin(), utf8_symbols.end()), utf8_symbols.end());

    if (utf8_symbols.empty()) {
        return;
    }

    const int glyph_ids = std::max(0, image_pak_ids_end(PACK_CUSTOM_FONT) - font_pack.index);
    const size_t max_symbols = glyph_ids / (size_t)raster_styles;
    if (utf8_symbols.size() > max_symbols) {
        logs::error("font: glyph ids do not fit in the %d ids from %d, %u of %u codepoints dropped", glyph_ids,
          font_pack.index, (unsigned)(utf8_symbols.size() - max_symbols), (unsigned)utf8_symbols.size());
        utf8_symbols.resize(max_symbols);
    }

    image_invalidate_pak_cache(PACK_CUSTOM_FONT);
    for (auto &mbmap : g_font_data.mbsymbols) {
        mbmap.clear();
    }

    font_pack.handle->cleanup_and_destroy();
    font_pack.handle->images_array.clear();
    font_pack.handle->entries_num = 0;
    images().set_pak_entries(PACK_CUSTOM_FONT, 0);

    // Initialize packer
    vec2i max_texture_sizes = g_render.get_max_image_size();
    font_packer.init(utf8_symbols.size() * (size_t)raster_styles, max_texture_sizes);

    int cp_index = 0;
    if (!font_options().custom_font.empty()) {
        symbols_font = font_options().custom_font.c_str();
    }

    if (!g_font_data.fill_font_packer(font_packer, font_pack, font_configs, utf8_symbols, symbols_font, cp_index)) {
        // TTF missing or unreadable (common for incomplete installs) — use embedded 5x7.
        logs::warn("font: TTF fill failed (%s) — using embedded GLCD fallback", symbols_font.c_str());
        cp_index = 0;
        font_pack.handle->images_array.clear();
        if (!fill_font_packer_internal_only(font_packer, font_pack, font_configs, utf8_symbols, symbols_font, cp_index)) {
            g_font_data.needs_regeneration = false;
            return;
        }
    }

    // Pack images into atlas
    font_packer.options.fail_policy = IMAGE_PACKER_NEW_IMAGE;
    font_packer.options.reduce_image_size = 1;
    font_packer.options.sort_by = IMAGE_PACKER_SORT_BY_AREA;

    image_packer_pack(font_packer);

    // Create atlas pages
    font_pack.handle->atlas_pages.reserve(font_packer.result.pages_needed);
    for (uint32_t i = 0; i < font_packer.result.pages_needed; ++i) {
        atlas_data_t atlas_data;
        atlas_data.width = i == font_packer.result.pages_needed - 1 ? font_packer.result.last_image_width : max_texture_sizes.x;
        atlas_data.height = i == font_packer.result.pages_needed - 1 ? font_packer.result.last_image_height : max_texture_sizes.y;
        atlas_data.bmp_size = atlas_data.width * atlas_data.height;
        atlas_data.temp.pixel_buffer = new color[atlas_data.bmp_size];
        memset(atlas_data.temp.pixel_buffer, 0, atlas_data.bmp_size * sizeof(uint32_t));
        atlas_data.texture = nullptr;
        font_pack.handle->atlas_pages.push_back(atlas_data);
    }

    // Finish filling in image and atlas information.
    for (int i = 0; i < font_pack.handle->images_array.size(); i++) {
        image_t &img = font_pack.handle->images_array.at(i);

        image_packer_rect &rect = font_packer.rects[i];
        img.atlas.index = rect.output.image_index;
        atlas_data_t *p_data = &font_pack.handle->atlas_pages.at(img.atlas.index);
        img.atlas.p_atlas = p_data;
        img.atlas.offset = rect.output.pos;

        // Load and convert image bitmap data
        image_copy_to_atlas(img);

        int image_id = font_pack.handle->global_image_index_offset + i;
        assert(image_id < 0xffff);
        imagepak::update_max_imgid(image_id);

        font_set_letter_id((e_font)img.temp.font_type, img.temp.symdeck, image_id, { img.temp.bearing_x, img.temp.bearing_y });
    }

    // Styles that do not own a raster alias the glyph map of their source style. The glyph
    // images are white, so each style's colour is applied by painter::img_letter().
    if (g_font_data.use_shared_rasters) {
        for (const auto& cfg : font_configs) {
            if (!cfg.shared_raster) {
                continue;
            }
            const auto& src = g_font_data.mbsymbols[cfg.raster_of];
            if (src.empty()) {
                logs::error("font: style %d aliases empty raster %d", (int)cfg.type, (int)cfg.raster_of);
                continue;
            }
            g_font_data.mbsymbols[cfg.type] = src;
        }
    }

    // Create textures from atlas data
    for (int i = 0; i < font_pack.handle->atlas_pages.size(); ++i) {
        atlas_data_t &atlas_data = font_pack.handle->atlas_pages.at(i);
        atlas_data.texture = g_render.create_texture_from_buffer(atlas_data.temp.pixel_buffer, atlas_data.width, atlas_data.height);
        assert(atlas_data.texture != nullptr);
        g_memory.track_pack_texture(font_pack.handle->name.c_str(), atlas_data.width, atlas_data.height, true);

#ifndef __ANDROID__
        // Keep pixel buffer on Android for GPU context-loss recreate (same as imagepak).
        delete[] atlas_data.temp.pixel_buffer;
        atlas_data.temp.pixel_buffer = nullptr;
#endif
    }

    // Remove pointers to raw data buffer in the images
    for (int i = 0; i < font_pack.handle->images_array.size(); ++i) {
        image_t &img = font_pack.handle->images_array.at(i);
        SDL_FreeSurface((SDL_Surface *)img.temp.surface);
        img.temp.surface = nullptr;
    }

    font_pack.handle->entries_num = font_pack.handle->images_array.size();
    images().set_pak_entries(PACK_CUSTOM_FONT, font_pack.handle->entries_num);
    image_packer_reset(font_packer);

    g_font_data.atlas_key = std::move(atlas_key);
    g_font_data.atlas_pak = font_pack.handle;
    g_font_data.atlas_entries = font_pack.entries_num;
    g_font_data.needs_regeneration = false;
}

void font_enable_sg3_fallback() {
    logs::warn("font: Pharaoh_Fonts.sg3 unavailable — enabling custom font fallback");
    g_font_data.force_utf_font = true;
    g_font_data.use_utf_font = true;
    font_atlas_regenerate();
    // Treat custom atlas as the active font pack for readiness checks.
    images().fonts_loaded = !g_font_data.mbsymbols[FONT_SMALL_PLAIN].empty();
}

void font_add_missing_glyph(uint32_t codepoint) {
    auto& data = g_font_data;

    if (codepoint < 32 || codepoint == 0xFFFD) {
        return;
    }

    if (data.missing_glyphs.insert(codepoint).second) {
        data.needs_regeneration = true;
    }
}

bool font_need_regeneration() {
    return g_font_data.needs_regeneration;
}

void ANK_PERMANENT_CALLBACK(event_language_changed, ev) {
    g_font_data.missing_glyphs.clear();
    g_font_data.needs_regeneration = true;
}

void ANK_REGISTER_APPLICATION_MODULE(font_module) {
    g_font_data.use_internal_only = font_options().internal_only;

    if (g_font_data.use_internal_only) {
        g_font_data.fill_font_packer = fill_font_packer_internal_only;
    } else if constexpr (platform.is_android()) {
        g_font_data.fill_font_packer = fill_font_packer_android;
    } else {
        g_font_data.fill_font_packer = fill_font_packer_pc;
    }

    frame_events().on_serial_part.add([]() {
        if (font_need_regeneration()) {
            font_atlas_regenerate();
            autoconfig_window::refresh_all();
        }
    });
}