#include "font.h"

#include "core/encoding/trad_chinese.h"
#include "core/log.h"
#include "core/memory_manager.h"
#include "image.h"
#include "js/js_register.h"
#include "graphics/font_raster.h"
#include "graphics/imagepak_holder.h"
#include "graphics/render_device.h"
#include "content/atlas_packer.h"
#include "core/vfs/vfs.h"
#include "game/game_config.h"
#include "core/frame_hooks.h"
#include "platform/platform.h"
#include "window/autoconfig_window.h"
#include "core/app_module.h"
#include "core/xvalue.h"
#include "game/game_events.h"
#include "game/localization.h"
#include "SDL_surface.h"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <set>
#include <string>
#include <vector>

void ANK_REGISTER_CONFIG_ITERATOR(config_load_external_fonts) {
    fonts().refresh();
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

fonts_t& fonts() {
    return xvalue<fonts_t>::ref();
}

fonts_t::fonts_t() : _font_mapping(CHAR_TO_FONT_IMAGE_DEFAULT), _font_definitions(DEFINITIONS_DEFAULT) {
    reset_raster_of();
}

fonts_t::~fonts_t() = default;

uint32_t fonts_t::base_color(e_font font) const {
    if (_shared_rasters) {
        // Glyphs are baked white and every style keeps its own colour in the definition.
        const font_definition* def = definition(font);
        return (def && def->color) ? def->color : COLOR_MASK_NONE;
    }

    if (font == FONT_SMALL_PLAIN || font == FONT_SMALL_OUTLINED || font == FONT_SMALL_SHADED)
        return COLOR_FONT_PLAIN;
    return COLOR_MASK_NONE;
}

static int image_y_offset_default(const uint8_t *c, int image_height, int line_height) {
    int offset = image_height - line_height;
    if (offset < 0) {
        offset = 0;
    }

    const bool use_utf_font = fonts().ttf_layout();
    // UTF-8 lead bytes of Latin-1 letters (U+0080..U+00FF) sit on the same baseline as ASCII in the bitmap font.
    const bool latin1_lead = (*c == 0xC2 || *c == 0xC3);
    if ((*c < 0x80 || *c == 0xE7 || latin1_lead) && !use_utf_font) {
        offset = 0;
    }

    if ((*c > 0x80 && !latin1_lead) || use_utf_font) {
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

const font_definition* fonts_t::definition(e_font font) const {
    if (font < 0 || font >= FONT_TYPES_MAX) {
        font = FONT_NORMAL_BLACK_ON_LIGHT;
    }
    return &_font_definitions[font];
}

font_definition* fonts_t::definition_ref(e_font font) {
    if (font < 0 || font >= FONT_TYPES_MAX) {
        font = FONT_NORMAL_BLACK_ON_LIGHT;
    }
    return &_font_definitions[font];
}

bool fonts_t::can_display(const uint8_t* character) {
    int dummy;
    const auto glyph = letter_id(&_font_definitions[FONT_NORMAL_BLACK_ON_LIGHT], character, &dummy);
    return glyph.imagid >= 0;
}

bool fonts_t::has_letter(const font_definition* def, const uint8_t* str) const {
    const auto& mbmap = glyphs(def->font);
    int num_bytes = 0;
    const uint32_t code = utf8_decode(str, &num_bytes);
    auto it = mbmap.find(code);
    if (it != mbmap.end()) {
        return true;
    }
    return (!_ttf_layout && code < 256 && _font_mapping[code] != 0);
}

font_glyph fonts_t::letter_id(const font_definition* def, const uint8_t* str, int* num_bytes) {
    if (_mode != e_font_mode::sg3_bitmap) {
        const auto& mbmap = glyphs(def->font);
        const uint32_t code = utf8_decode(str, num_bytes);
        auto it = mbmap.find(code);
        if (it != mbmap.end()) {
            return it->second;
        }

        add_missing_glyph(code);
        return { 0xffffffff, -1 };
    } else if (*str >= 0x80) {
        const uint32_t code = utf8_decode(str, num_bytes);
        if (code < 256 && _font_mapping[code]) {
            font_glyph r;
            r.code = code;
            r.imagid = _font_mapping[code] + def->image_offset - 1;
            return r;
        }
    } else {
        *num_bytes = 1;
        if (!_font_mapping[*str]) {
            return { 0xffffffff, -1 };
        }

        font_glyph r;
        r.code = *str;
        r.imagid = _font_mapping[*str] + def->image_offset - 1;

        return r;
    }

    return { 0xffffffff, -1 };
}

void fonts_t::reset_raster_of() {
    for (int i = 0; i < FONT_TYPES_MAX; ++i) {
        _raster_of[i] = (e_font)i;
    }
}

void fonts_t::set_letter_id(e_font font, uint32_t character, int imgid, vec2i bearing) {
    auto& mbmap = _mbsymbols[font];
    mbmap[character] = { character, imgid, bearing };
}

std::string fonts_t::atlas_key(const game_language& lang) const {
    auto str = [](const xstring& s) { return std::string(s.c_str() ? s.c_str() : ""); };
    std::string key
      = str(lang.lang) + '\n' + str(lang.font) + '\n' + str(lang.symbols) + '\n' + str(custom_font) + '\n';
    key += lang.is_bitmap_font ? '1' : '0';
    key += image_pak_is_loaded(PACK_FONT) ? '1' : '0';
    key += internal_only ? '1' : '0';
    for (const auto& cfg : lang.font_configs) {
        char row[128];
        snprintf(row, sizeof(row), "\n%d %08x %d %d %d %d %d %d %d", (int)cfg.type, cfg.color, (int)cfg.bold,
          (int)cfg.shadow_offset, (int)cfg.size, (int)cfg.line_height, (int)cfg.letter_spacing, (int)cfg.shared_raster,
          (int)cfg.raster_of);
        key += row;
    }
    return key;
}

bool fonts_t::atlas_current(const imagepak_handle& font_pack, const game_language& lang) const {
    const bool atlas_built
      = font_pack.handle && font_pack.handle == _atlas_pak && font_pack.entries_num == _atlas_entries;
    return atlas_built && _atlas_key == atlas_key(lang);
}

void fonts_t::refresh() {
    if (atlas_current(*images().slot(PACK_CUSTOM_FONT), localization().current_language())) {
        if (!_dirty || append_pending_glyphs()) {
            return;
        }
    }
    regenerate();
}

void fonts_t::update() {
    if (!_dirty) {
        return;
    }

    if (!append_pending_glyphs()) {
        regenerate();
    }
    autoconfig_window::refresh_all();
}

void fonts_t::select_mode(const game_language& lang) {
    _ttf_layout = !lang.is_bitmap_font || !image_pak_is_loaded(PACK_FONT) || !custom_font.empty();
    if (_mode != e_font_mode::internal_glcd) {
        _mode = _ttf_layout ? e_font_mode::ttf : e_font_mode::sg3_bitmap;
    }

    // CJK packs reuse one rasterised atlas across several styles: PACK_CUSTOM_FONT owns only
    // 6500 image ids, so 11 styles x N ideographs never fits. Count the styles that really
    // rasterise; the rest are aliased onto them and tinted at draw time.
    _shared_rasters = false;
    for (const auto& cfg : lang.font_configs) {
        if (_ttf_layout && cfg.shared_raster) {
            _shared_rasters = true;
            break;
        }
    }
}

int fonts_t::raster_styles(const font_configs_t& font_configs) const {
    int count = 0;
    for (const auto& cfg : font_configs) {
        if (!_shared_rasters || !cfg.shared_raster) {
            ++count;
        }
    }
    return std::max(count, 1);
}

void fonts_t::apply_font_configs(const font_configs_t& font_configs) {
    // Reset before applying font_configs so a previous session's tweaks never leak into an EN run.
    _font_definitions = DEFINITIONS_DEFAULT;

    for (const auto& cfg : font_configs) {
        font_definition* def = definition_ref(cfg.type);
        def->line_height = cfg.line_height;
        def->letter_spacing = cfg.letter_spacing;
        def->color = cfg.color;
    }
}

font_utf8_symbols_t fonts_t::symbol_set(const game_language& lang) const {
    font_utf8_symbols_t symbols;
    lang.decode_symbols(symbols);

    // Add basic latin characters (ASCII 32-126) to ensure they are always generated from the TTF font
    // This ensures visual consistency between latin and UTF-8 characters
    for (uint32_t codepoint = 0; codepoint <= 126; ++codepoint) {
        symbols.push_back(codepoint);
    }

    for (uint32_t missing_codepoint : _missing_glyphs) {
        symbols.push_back(missing_codepoint);
    }

    std::sort(symbols.begin(), symbols.end());
    symbols.erase(std::unique(symbols.begin(), symbols.end()), symbols.end());
    return symbols;
}

static int glyph_id_budget(const imagepak_handle& font_pack) {
    return std::max(0, image_pak_ids_end(PACK_CUSTOM_FONT) - font_pack.index);
}

static void drop_symbols_over_id_budget(font_utf8_symbols_t& symbols, int raster_styles,
  const imagepak_handle& font_pack) {
    const int glyph_ids = glyph_id_budget(font_pack);
    const size_t max_symbols = glyph_ids / (size_t)raster_styles;
    if (symbols.size() > max_symbols) {
        logs::error("font: glyph ids do not fit in the %d ids from %d, %u of %u codepoints dropped", glyph_ids,
          font_pack.index, (unsigned)(symbols.size() - max_symbols), (unsigned)symbols.size());
        symbols.resize(max_symbols);
    }
}

void fonts_t::clear_atlas(imagepak_handle& font_pack) {
    image_invalidate_pak_cache(PACK_CUSTOM_FONT);
    for (auto& mbmap : _mbsymbols) {
        mbmap.clear();
    }
    reset_raster_of();

    font_pack.handle->cleanup_and_destroy();
    font_pack.handle->images_array.clear();
    font_pack.handle->entries_num = 0;
    images().set_pak_entries(PACK_CUSTOM_FONT, 0);
}

static void add_glyph_image(image_packer_rect& rect, imagepak_handle& font_pack, const font_config& cfg,
  uint32_t codepoint, const font_glyph_bitmap& bitmap, int sgx_index) {
    image_t img;
    img.pak_name = font_pack.handle->name;
    img.sgx_index = sgx_index;
    img.data_length = -1;
    img.uncompressed_length = -1;
    img.unk00 = -1;
    img.start_index = font_pack.handle->global_image_index_offset;
    img.offset_mirror = 0;

    uint32_t Rmask = 0x000000FF;
    uint32_t Gmask = 0x0000FF00;
    uint32_t Bmask = 0x00FF0000;
    uint32_t Amask = 0xFF000000;

    SDL_Surface* surface
      = SDL_CreateRGBSurface(SDL_SWSURFACE, bitmap.width, bitmap.height, 32, Rmask, Gmask, Bmask, Amask);
    if (surface) {
        memcpy(surface->pixels, bitmap.pixels.data(), bitmap.pixels.size() * sizeof(uint32_t));
    }

    img.width = surface ? surface->w : 0;
    img.height = surface ? surface->h : 0;
    img.temp.surface = (void*)surface;
    img.temp.bearing_x = bitmap.bearing.x;
    img.temp.bearing_y = bitmap.bearing.y;
    img.temp.symdeck = codepoint;
    img.temp.font_type = cfg.type;

    img.unk03 = -1;
    img.animation.num_sprites = -1;
    img.animation.unk04 = -1;
    img.animation.sprite_offset = {-1, -1};
    img.animation.unk05 = -1;
    img.animation.unk06 = -1;
    img.animation.unk07 = -1;
    img.animation.unk08 = -1;
    img.animation.unk09 = -1;
    img.animation.can_reverse = false;
    img.animation.unk10 = -1;
    img.type = -1;
    img.is_fully_compressed = false;
    img.is_external = false;
    img.has_isometric_top = false;
    img.unk11 = -1;
    img.unk12 = -1;
    img.bmp.group_id = 0;
    img.bmp.name = "custom_font";
    img.bmp.entry_index = 0;
    img.unk13 = -1;
    img.animation.speed_id = 1;
    img.unk14 = -1;
    img.unk15 = -1;
    img.unk16 = -1;
    img.unk17 = -1;
    img.unk18 = -1;
    img.unk20 = -1;

    rect.input.width = img.width;
    rect.input.height = img.height;

    font_pack.handle->images_array.push_back(img);
}

void fonts_t::make_rasterizer(const game_language& lang) {
    const vfs::path symbols_font = custom_font.empty() ? lang.font.c_str() : custom_font.c_str();

    if (_mode == e_font_mode::internal_glcd) {
        _rasterizer = font_rasterizer_glcd();
    } else if constexpr (platform.is_android()) {
        _rasterizer = font_rasterizer_ttf_android(symbols_font);
    } else {
        _rasterizer = font_rasterizer_ttf_file(symbols_font);
    }

    if (!_rasterizer) {
        // TTF missing or unreadable (common for incomplete installs) — use embedded 5x7.
        logs::warn("font: TTF fill failed (%s) — using embedded GLCD fallback", symbols_font.c_str());
        _rasterizer = font_rasterizer_glcd();
    }
}

static int rasterized_styles(const font_configs_t& font_configs) {
    int count = 0;
    for (const auto& cfg : font_configs) {
        count += cfg.shared_raster ? 0 : 1;
    }
    return count;
}

void fonts_t::rasterize_glyphs(image_packer& font_packer, imagepak_handle& font_pack,
  const font_configs_t& font_configs, span_const<uint32_t> codepoints) {
    const int first_image = (int)font_pack.handle->images_array.size();
    int rect_index = 0;
    font_glyph_bitmap bitmap;
    for (const auto& cfg : font_configs) {
        if (cfg.shared_raster) {
            continue; // aliased style: glyphs are copied from its raster source
        }
        for (uint32_t codepoint : codepoints) {
            _rasterizer->rasterize(cfg, codepoint, bitmap);
            add_glyph_image(font_packer.rects[rect_index], font_pack, cfg, codepoint, bitmap, first_image + rect_index);
            ++rect_index;
        }
    }
}

void fonts_t::place_glyphs(image_packer& font_packer, imagepak_handle& font_pack, vec2i max_texture_sizes,
  int first_image) {
    font_packer.options.fail_policy = IMAGE_PACKER_NEW_IMAGE;
    font_packer.options.reduce_image_size = 1;
    font_packer.options.sort_by = IMAGE_PACKER_SORT_BY_AREA;

    image_packer_pack(font_packer);

    auto& pages = font_pack.handle->atlas_pages;
    const int first_page = (int)pages.size();
    pages.reserve(pages.size() + font_packer.result.pages_needed);
    for (uint32_t i = 0; i < font_packer.result.pages_needed; ++i) {
        atlas_data_t atlas_data;
        atlas_data.width = i == font_packer.result.pages_needed - 1 ? font_packer.result.last_image_width : max_texture_sizes.x;
        atlas_data.height = i == font_packer.result.pages_needed - 1 ? font_packer.result.last_image_height : max_texture_sizes.y;
        atlas_data.bmp_size = atlas_data.width * atlas_data.height;
        atlas_data.temp.pixel_buffer = new color[atlas_data.bmp_size];
        memset(atlas_data.temp.pixel_buffer, 0, atlas_data.bmp_size * sizeof(uint32_t));
        atlas_data.texture = nullptr;
        pages.push_back(atlas_data);
    }

    for (int i = 0; i < first_image; i++) {
        image_t& img = font_pack.handle->images_array.at(i);
        img.atlas.p_atlas = &pages.at(img.atlas.index);
    }

    for (int i = first_image; i < font_pack.handle->images_array.size(); i++) {
        image_t &img = font_pack.handle->images_array.at(i);

        image_packer_rect& rect = font_packer.rects[i - first_image];
        img.atlas.index = first_page + rect.output.image_index;
        atlas_data_t* p_data = &pages.at(img.atlas.index);
        img.atlas.p_atlas = p_data;
        img.atlas.offset = rect.output.pos;

        image_copy_to_atlas(img);

        int image_id = font_pack.handle->global_image_index_offset + i;
        assert(image_id < 0xffff);
        imagepak::update_max_imgid(image_id);

        set_letter_id((e_font)img.temp.font_type, img.temp.symdeck, image_id, {img.temp.bearing_x, img.temp.bearing_y});
    }
}

void fonts_t::alias_shared_rasters(const font_configs_t& font_configs) {
    if (!_shared_rasters) {
        return;
    }

    // Styles that do not own a raster alias the glyph map of their source style. The glyph
    // images are white, so each style's colour is applied by painter::img_letter().
    for (const auto& cfg : font_configs) {
        if (!cfg.shared_raster) {
            continue;
        }
        if (glyphs(cfg.raster_of).empty()) {
            logs::error("font: style %d aliases empty raster %d", (int)cfg.type, (int)cfg.raster_of);
            continue;
        }
        _raster_of[cfg.type] = _raster_of[cfg.raster_of];
    }
}

static void upload_atlas(imagepak_handle& font_pack, int first_page, int first_image) {
    for (int i = first_page; i < font_pack.handle->atlas_pages.size(); ++i) {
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

    for (int i = first_image; i < font_pack.handle->images_array.size(); ++i) {
        image_t &img = font_pack.handle->images_array.at(i);
        SDL_FreeSurface((SDL_Surface *)img.temp.surface);
        img.temp.surface = nullptr;
    }

    font_pack.handle->entries_num = font_pack.handle->images_array.size();
    images().set_pak_entries(PACK_CUSTOM_FONT, font_pack.handle->entries_num);
}

bool fonts_t::append_pending_glyphs() {
    auto& font_pack = *images().slot(PACK_CUSTOM_FONT);
    const game_language& lang = localization().current_language();
    if (!_rasterizer || _pending_glyphs.empty() || !atlas_current(font_pack, lang)) {
        return false;
    }

    const int first_image = (int)font_pack.handle->images_array.size();
    const int first_page = (int)font_pack.handle->atlas_pages.size();
    const size_t count = _pending_glyphs.size() * (size_t)rasterized_styles(lang.font_configs);
    if (count == 0 || first_image + count > (size_t)glyph_id_budget(font_pack)) {
        return false;
    }

    const std::vector<uint32_t> codepoints(_pending_glyphs.begin(), _pending_glyphs.end());
    _pending_glyphs.clear();

    image_invalidate_pak_cache(PACK_CUSTOM_FONT);
    image_packer font_packer;
    const vec2i max_texture_sizes = g_render.get_max_image_size();
    font_packer.init(count, max_texture_sizes);

    rasterize_glyphs(font_packer, font_pack, lang.font_configs, make_span(codepoints));
    place_glyphs(font_packer, font_pack, max_texture_sizes, first_image);
    upload_atlas(font_pack, first_page, first_image);
    image_packer_reset(font_packer);

    _atlas_entries = font_pack.entries_num;
    _dirty = false;
    return true;
}

void fonts_t::regenerate() {
    auto& font_pack = *images().slot(PACK_CUSTOM_FONT);

    if (!font_pack.handle) {
        return;
    }

#ifdef __EMSCRIPTEN__
    // On Emscripten do not load custom TTF fonts; use built-in Pharaoh_Fonts only
    _ttf_layout = false;
    if (_mode == e_font_mode::ttf) {
        _mode = e_font_mode::sg3_bitmap;
    }
    _dirty = false;
    return;
#endif

    const game_language& lang = localization().current_language();
    std::string key = atlas_key(lang);

    select_mode(lang);
    const int styles = raster_styles(lang.font_configs);
    apply_font_configs(lang.font_configs);

    font_utf8_symbols_t symbols = symbol_set(lang);
    if (symbols.empty()) {
        return;
    }
    drop_symbols_over_id_budget(symbols, styles, font_pack);
    _pending_glyphs.clear();

    clear_atlas(font_pack);

    image_packer font_packer;
    const vec2i max_texture_sizes = g_render.get_max_image_size();
    font_packer.init(symbols.size() * (size_t)styles, max_texture_sizes);

    make_rasterizer(lang);
    rasterize_glyphs(font_packer, font_pack, lang.font_configs, make_span(symbols));

    place_glyphs(font_packer, font_pack, max_texture_sizes, 0);
    alias_shared_rasters(lang.font_configs);
    upload_atlas(font_pack, 0, 0);
    image_packer_reset(font_packer);

    _atlas_key = std::move(key);
    _atlas_pak = font_pack.handle;
    _atlas_entries = font_pack.entries_num;
    _dirty = false;
}

void fonts_t::enable_sg3_fallback() {
    logs::warn("font: Pharaoh_Fonts.sg3 unavailable — enabling custom font fallback");
    _ttf_layout = true;
    if (_mode != e_font_mode::internal_glcd) {
        _mode = e_font_mode::ttf;
    }
    regenerate();
    // Treat custom atlas as the active font pack for readiness checks.
    images().fonts_loaded = !glyphs(FONT_SMALL_PLAIN).empty();
}

void fonts_t::add_missing_glyph(uint32_t codepoint) {
    if (codepoint < 32 || codepoint == 0xFFFD) {
        return;
    }

    if (_missing_glyphs.insert(codepoint).second) {
        _pending_glyphs.insert(codepoint);
        _dirty = true;
    }
}

void fonts_t::language_changed() {
    _missing_glyphs.clear();
    _pending_glyphs.clear();
    _dirty = true;
}

void fonts_t::init() {
    if (internal_only) {
        _mode = e_font_mode::internal_glcd;
    }
}

void ANK_PERMANENT_CALLBACK(event_language_changed, ev) {
    fonts().language_changed();
}

void ANK_REGISTER_APPLICATION_MODULE(font_module) {
    fonts().init();

    frame_events().on_serial_part.add([]() { fonts().update(); });
}
