#include "font.h"

#include "core/log.h"
#include "core/memory_manager.h"
#include "image.h"
#include "core/config_registry.h"
#include "core/color.h"
#include "das/das_vm.h"
#include "graphics/font_raster.h"
#include "graphics/imagepak_holder.h"
#include "graphics/render_device.h"
#include "content/atlas_packer.h"
#include "core/vfs/vfs.h"
#include "game/game_config.h"
#include "core/frame_hooks.h"
#include "platform/platform.h"
#include "window/autoconfig_window.h"
#include "window/window_info.h"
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

static das_table_reset reset_font_tables([] { fonts().clear_tables(); });

void ANK_REGISTER_CONFIG_ITERATOR(config_load_external_fonts) {
    fonts().apply_tables();
    fonts().refresh();
}

const e_font_tokens_t ANK_CONFIG_ENUM(e_font_tokens);

static constexpr pcstr FALLBACK_FONT = "data/NotoSansSC-Regular.ttf";

enum E_MULTIBYTE {
    MULTIBYTE_NONE = 0,
    MULTIBYTE_TRADITIONAL_CHINESE = 1,
    MULTIBYTE_SIMPLIFIED_CHINESE = 2,
    MULTIBYTE_KOREAN = 3,
};

fonts_t& fonts() {
    return xvalue<fonts_t>::ref();
}

fonts_t::fonts_t() {
    reset_raster_of();
}

fonts_t::~fonts_t() = default;

bool fonts_t::same_definitions(const font_definition& a, const font_definition& b) {
    return a.font == b.font && a.image_offset == b.image_offset && a.multibyte_image_offset == b.multibyte_image_offset
           && a.space_width == b.space_width && a.letter_spacing == b.letter_spacing && a.line_height == b.line_height
           && a.color == b.color;
}

bool fonts_t::same_letter_styles(const font_letter_style& a, const font_letter_style& b) {
    return a.tint == b.tint && a.shadow_color == b.shadow_color && a.shadow_offset == b.shadow_offset
           && a.bitmap_shadow_passes == b.bitmap_shadow_passes && a.ttf_shadow_passes == b.ttf_shadow_passes;
}

bool fonts_t::same_tables(const font_tables_t& a, const font_tables_t& b) {
    return a.empty == b.empty && a.sg3_glyphs == b.sg3_glyphs
           && std::equal(a.definitions.begin(), a.definitions.end(), b.definitions.begin(), same_definitions)
           && std::equal(a.letter_styles.begin(), a.letter_styles.end(), b.letter_styles.begin(), same_letter_styles);
}

void fonts_t::clear_tables() {
    _loaded_tables = {};
}

void fonts_t::add_font(const font_definition& definition, const xstring& hint) {
    if (definition.font < 0 || definition.font >= FONT_TYPES_MAX) {
        logs::warn("font: font %d \"%s\" is ignored, there are %d fonts", (int)definition.font, hint.c_str(),
          (int)FONT_TYPES_MAX);
        return;
    }
    _loaded_tables.definitions[definition.font] = definition;
    _loaded_tables.letter_styles[definition.font].tint = definition.tint;
    _loaded_tables.empty = false;
}

void fonts_t::add_font_shadow(e_font font, uint32_t color, vec2i offset, int bitmap_passes, int ttf_passes) {
    if (font < 0 || font >= FONT_TYPES_MAX) {
        logs::warn("font: the shadow of font %d is ignored, there are %d fonts", (int)font, (int)FONT_TYPES_MAX);
        return;
    }
    font_letter_style& style = _loaded_tables.letter_styles[font];
    style = {style.tint, color, offset, bitmap_passes, ttf_passes};
}

void fonts_t::add_glyph(uint32_t code, int glyph, const xstring& hint) {
    if (code >= _loaded_tables.sg3_glyphs.size()) {
        logs::warn("font: glyph of code %d \"%s\" is ignored, codes are below %d", (int)code, hint.c_str(),
          (int)_loaded_tables.sg3_glyphs.size());
        return;
    }
    _loaded_tables.sg3_glyphs[code] = glyph;
}

void fonts_t::apply_tables() {
    if (_loaded_tables.empty) {
        logs::error("font: no font is defined in the scripts");
        return;
    }
    if (same_tables(_loaded_tables, _tables)) {
        return;
    }

    _dirty |= !_tables.empty;
    _tables = _loaded_tables;
    _font_definitions = _tables.definitions;
    resolve_letter_styles();
}

void fonts_t::resolve_letter_styles() {
    for (auto& def : _font_definitions) {
        const font_letter_style& style = _tables.letter_styles[def.font];
        def.tint = style.tint;
        if (_shared_rasters) {
            // Glyphs are baked white and every style keeps its own colour in the definition.
            def.tint = def.color ? def.color : COLOR_MASK_NONE;
        }
        def.shadow_color = style.shadow_color;
        def.shadow_offset = style.shadow_offset;
        def.shadow_passes = _ttf_layout ? style.ttf_shadow_passes : style.bitmap_shadow_passes;
    }
}

int fonts_t::image_y_offset(const uint8_t* c, int image_height, int line_height) const {
    int offset = image_height - line_height;
    if (offset < 0) {
        offset = 0;
    }

    const bool use_utf_font = _ttf_layout;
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
    int num_bytes = 1;
    const auto glyph = letter_id(&_font_definitions[FONT_NORMAL_BLACK_ON_LIGHT], character, &num_bytes);
    if (glyph.imagid >= 0) {
        return true;
    }
    return _mode != e_font_mode::sg3_bitmap && _pending_glyphs.count(encoding_utf8_decode(character, &num_bytes)) > 0;
}

font_glyph fonts_t::letter_id(const font_definition* def, const uint8_t* str, int* num_bytes) {
    if (*str == '@') {
        *num_bytes = 1;
        return {0xffffffff, -1};
    }

    if (_mode != e_font_mode::sg3_bitmap) {
        const auto& mbmap = glyphs(def->font);
        const uint32_t code = encoding_utf8_decode(str, num_bytes);
        auto it = mbmap.find(code);
        if (it != mbmap.end()) {
            return it->second;
        }

        add_missing_glyph(code);
        return { 0xffffffff, -1 };
    } else if (*str >= 0x80) {
        const uint32_t code = encoding_utf8_decode(str, num_bytes);
        if (code < 256 && _tables.sg3_glyphs[code]) {
            font_glyph r;
            r.code = code;
            r.imagid = _tables.sg3_glyphs[code] + def->image_offset - 1;
            return r;
        }
    } else {
        *num_bytes = 1;
        if (!_tables.sg3_glyphs[*str]) {
            return { 0xffffffff, -1 };
        }

        font_glyph r;
        r.code = *str;
        r.imagid = _tables.sg3_glyphs[*str] + def->image_offset - 1;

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
    key += images().is_loaded(PACK_FONT) ? '1' : '0';
    key += internal_only ? '1' : '0';
    for (const auto& cfg : lang.font_configs) {
        char row[256];
        snprintf(row, sizeof(row), "\n%d %08x %d %d %d %d %d %d %d %d %d %d %.3f %.3f %08x %.3f %d %08x %d %08x %d %d %d %08x %.3f %d %d %d %.3f %.3f %d %.3f %d %d %d",
          (int)cfg.type, cfg.color, (int)cfg.bold, (int)cfg.shadow_offset, (int)cfg.size, (int)cfg.line_height,
          (int)cfg.letter_spacing, (int)cfg.shared_raster, (int)cfg.raster_of, cfg.y_offset, cfg.embolden_x,
          cfg.embolden_y, (double)cfg.scale_x, (double)cfg.scale_y, cfg.bevel_color, (double)cfg.bevel_strength, cfg.outline,
          cfg.outline_color, cfg.shadow_passes, cfg.shadow_color, cfg.shadow_dx, cfg.shadow_dy, cfg.alpha_threshold,
          cfg.bevel_shade_color, (double)cfg.bevel_shade_strength, cfg.bevel_inner,
          cfg.ttf_letter_spacing_delta, cfg.ttf_line_height_delta, (double)cfg.bevel_light_x, (double)cfg.bevel_light_y,
          cfg.supersample, (double)cfg.skew_x, cfg.bevel_outside, cfg.glyph_pad, cfg.bevel_reach);
        key += row;
    }
    return key;
}

bool fonts_t::atlas_current(const imagepak_slot& font_pack, const game_language& lang) const {
    const bool atlas_built
      = font_pack.handle && font_pack.handle.get() == _atlas_pak && font_pack.entries_num == _atlas_entries;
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

    if (_reload_windows) {
        _reload_windows = false;
        autoconfig_window::refresh_all();
        info_windows().load_configs();
    }
}

void fonts_t::select_mode(const game_language& lang) {
    _ttf_layout = !lang.is_bitmap_font || !images().is_loaded(PACK_FONT) || !custom_font.empty();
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
    _font_definitions = _tables.definitions;

    for (const auto& cfg : font_configs) {
        font_definition* def = definition_ref(cfg.type);
        def->line_height = cfg.line_height + (_ttf_layout ? cfg.ttf_line_height_delta : 0);
        def->letter_spacing = cfg.letter_spacing + (_ttf_layout ? cfg.ttf_letter_spacing_delta : 0);
        def->color = cfg.color;
        def->y_offset = _ttf_layout ? cfg.y_offset : 0;
        def->outline = _ttf_layout ? cfg.outline : 0;
        def->outline_color = _ttf_layout ? cfg.outline_color : 0;
        def->glyph_pad = _ttf_layout ? cfg.glyph_pad : 0;
    }
    resolve_letter_styles();

    if (_ttf_layout) {
        for (const auto& cfg : font_configs) {
            if (cfg.shadow_passes <= 0) {
                continue;
            }
            font_definition* def = definition_ref(cfg.type);
            def->shadow_passes = cfg.shadow_passes;
            def->shadow_offset = {cfg.shadow_dx, cfg.shadow_dy};
            if (cfg.shadow_color) {
                def->shadow_color = cfg.shadow_color;
            }
        }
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

int fonts_t::glyph_id_budget(const imagepak_slot& font_pack) {
    return std::max(0, images().ids_end(PACK_CUSTOM_FONT) - font_pack.config.index);
}

void fonts_t::drop_symbols_over_id_budget(font_utf8_symbols_t& symbols, int raster_styles,
  const imagepak_slot& font_pack) {
    const int glyph_ids = glyph_id_budget(font_pack);
    const size_t max_symbols = glyph_ids / (size_t)raster_styles;
    if (symbols.size() > max_symbols) {
        logs::error("font: glyph ids do not fit in the %d ids from %d, %u of %u codepoints dropped", glyph_ids,
          font_pack.config.index, (unsigned)(symbols.size() - max_symbols), (unsigned)symbols.size());
        symbols.resize(max_symbols);
    }
}

void fonts_t::clear_atlas(imagepak_slot& font_pack) {
    images().invalidate_cache(PACK_CUSTOM_FONT);
    for (auto& mbmap : _mbsymbols) {
        mbmap.clear();
    }
    reset_raster_of();

    font_pack.handle->cleanup_and_destroy();
    font_pack.handle->images_array.clear();
    font_pack.handle->entries_num = 0;
    images().set_pak_entries(PACK_CUSTOM_FONT, 0);
}

void fonts_t::add_glyph_image(image_packer_rect& rect, imagepak_slot& font_pack, const font_config& cfg,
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

std::unique_ptr<font_rasterizer> fonts_t::open_font(const vfs::path& font, bool required) {
    if constexpr (platform.is_android()) {
        return font_rasterizer_ttf_android(font, required);
    } else {
        return font_rasterizer_ttf_file(font);
    }
}

void fonts_t::make_rasterizer(const game_language& lang) {
    const vfs::path symbols_font = custom_font.empty() ? lang.font.c_str() : custom_font.c_str();

    _rasterizer = _mode == e_font_mode::internal_glcd ? font_rasterizer_glcd() : open_font(symbols_font, true);
    _fallback_rasterizer.reset();
    _fallback_opened = symbols_font == FALLBACK_FONT;

    if (!_rasterizer) {
        // TTF missing or unreadable (common for incomplete installs) — use embedded 5x7.
        logs::warn("font: TTF fill failed (%s) — using embedded GLCD fallback", symbols_font.c_str());
        _rasterizer = font_rasterizer_glcd();
    }
}

int fonts_t::rasterized_styles(const font_configs_t& font_configs) {
    int count = 0;
    for (const auto& cfg : font_configs) {
        count += cfg.shared_raster ? 0 : 1;
    }
    return count;
}

void fonts_t::rasterize_glyph(const font_config& cfg, uint32_t codepoint, font_glyph_bitmap& bitmap) {
    if (_rasterizer->rasterize(cfg, codepoint, bitmap) || codepoint < ' ') {
        return;
    }

    if (!_fallback_opened) {
        _fallback_opened = true;
        _fallback_rasterizer = open_font(FALLBACK_FONT, false);
    }

    font_glyph_bitmap other;
    if (_fallback_rasterizer && _fallback_rasterizer->rasterize(cfg, codepoint, other)) {
        bitmap = std::move(other);
    }
}

void fonts_t::rasterize_glyphs(image_packer& font_packer, imagepak_slot& font_pack, const font_configs_t& font_configs,
  span_const<uint32_t> codepoints) {
    const int first_image = (int)font_pack.handle->images_array.size();
    int rect_index = 0;
    font_glyph_bitmap bitmap;
    for (const auto& cfg : font_configs) {
        if (cfg.shared_raster) {
            continue; // aliased style: glyphs are copied from its raster source
        }
        for (uint32_t codepoint : codepoints) {
            rasterize_glyph(cfg, codepoint, bitmap);
            add_glyph_image(font_packer.rects[rect_index], font_pack, cfg, codepoint, bitmap, first_image + rect_index);
            ++rect_index;
        }
    }
}

void fonts_t::place_glyphs(image_packer& font_packer, imagepak_slot& font_pack, vec2i max_texture_sizes,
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

        image_copy_to_atlas(img, static_cast<const color*>(static_cast<SDL_Surface*>(img.temp.surface)->pixels));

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

void fonts_t::upload_atlas(imagepak_slot& font_pack, int first_page, int first_image) {
    for (int i = first_page; i < font_pack.handle->atlas_pages.size(); ++i) {
        atlas_data_t &atlas_data = font_pack.handle->atlas_pages.at(i);
        atlas_data.texture = g_render.create_texture_from_buffer(atlas_data.temp.pixel_buffer, atlas_data.width, atlas_data.height);
        assert(atlas_data.texture != nullptr);
        g_memory.track_pack_texture(font_pack.handle->name.c_str(), atlas_data.width, atlas_data.height, true);

        if constexpr (!platform.is_android()) {
            // Keep pixel buffer on Android for GPU context-loss recreate (same as imagepak).
            delete[] atlas_data.temp.pixel_buffer;
            atlas_data.temp.pixel_buffer = nullptr;
        }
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

    images().invalidate_cache(PACK_CUSTOM_FONT);
    image_packer font_packer;
    const vec2i max_texture_sizes = g_render.get_max_image_size();
    font_packer.init(static_cast<unsigned int>(count), max_texture_sizes);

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

    if constexpr (platform.is_emscripten()) {
        // On Emscripten do not load custom TTF fonts; use built-in Pharaoh_Fonts only
        _ttf_layout = false;
        if (_mode == e_font_mode::ttf) {
            _mode = e_font_mode::sg3_bitmap;
        }
        resolve_letter_styles();
        _dirty = false;
        return;
    }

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
    font_packer.init(static_cast<unsigned int>(symbols.size() * (size_t)styles), max_texture_sizes);

    make_rasterizer(lang);
    rasterize_glyphs(font_packer, font_pack, lang.font_configs, make_span(symbols));

    place_glyphs(font_packer, font_pack, max_texture_sizes, 0);
    alias_shared_rasters(lang.font_configs);
    upload_atlas(font_pack, 0, 0);
    image_packer_reset(font_packer);

    _atlas_key = std::move(key);
    _atlas_pak = font_pack.handle.get();
    _atlas_entries = font_pack.entries_num;
    _dirty = false;
}

void fonts_t::enable_sg3_fallback() {
    logs::warn("font: Pharaoh_Fonts.sg3 unavailable — enabling custom font fallback");
    _ttf_layout = true;
    if (_mode != e_font_mode::internal_glcd) {
        _mode = e_font_mode::ttf;
    }
    resolve_letter_styles();
    regenerate();
    // Treat custom atlas as the active font pack for readiness checks.
    images().set_fonts_ready(!glyphs(FONT_SMALL_PLAIN).empty());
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
    _reload_windows = true;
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
