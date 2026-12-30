#pragma once

#include "core/config_reflect.h"
#include "core/stable_array.h"
#include "core/svector.h"

#include <cstdint>
#include <functional>

enum e_font {
    FONT_SMALL_PLAIN = 0,
    FONT_NORMAL_BLACK_ON_LIGHT,
    FONT_NORMAL_WHITE_ON_DARK,
    FONT_NORMAL_YELLOW, // Yellow font for Pharaoh
    FONT_NORMAL_BLUE,   // Blue font for Pharaoh
    FONT_LARGE_BLACK_ON_LIGHT,
    FONT_LARGE_BLACK_ON_DARK,
    FONT_SMALL_OUTLINED,
    FONT_NORMAL_BLACK_ON_DARK,
    FONT_SMALL_SHADED,
    FONT_MENU_BLACK_ON_LIGHT,
    FONT_TYPES_MAX,
    FONT_INVALID = 0xff
};

struct font_config {
    e_font type;
    uint32_t color;
    bool bold;
    int8_t shadow_offset;
    uint8_t size;
    uint8_t line_height;
    int8_t letter_spacing;
    // CJK packs reuse one rasterised glyph set across several styles to stay inside the
    // 16-bit image-id budget (PACK_CUSTOM_FONT only owns 6500 ids). A shared_raster style draws
    // the white glyphs of style raster_of and tints them at draw time.
    bool shared_raster;
    e_font raster_of;
    // TTF tuning knobs; 0 means "keep the legacy behaviour / inherit the style in look/fonts.das".
    // embolden_x/y are in 1/64 px, outline is in px, scale_x/scale_y <= 0 means 1.0.
    // ttf_letter_spacing_delta / ttf_line_height_delta are added in TTF layout only, so a
    // bitmap language can keep its spacing while its TTF fallback gets tuned metrics.
    int y_offset;
    int embolden_x;
    int embolden_y;
    float scale_x;
    float scale_y;
    uint32_t bevel_color;
    float bevel_strength;
    int outline;
    uint32_t outline_color;
    int shadow_passes;
    uint32_t shadow_color;
    int shadow_dx;
    int shadow_dy;
    int alpha_threshold;
    uint32_t bevel_shade_color;
    float bevel_shade_strength;
    int bevel_inner;
    int ttf_letter_spacing_delta;
    int ttf_line_height_delta;
    float bevel_light_x;
    float bevel_light_y;
    int supersample;
    float skew_x;
    int bevel_outside;
    int glyph_pad;
    int bevel_reach;
};
ANK_CONFIG_STRUCT(font_config, type, size, color, bold, line_height, letter_spacing, shared_raster, raster_of,
  ttf_letter_spacing_delta, embolden_x, embolden_y, outline, outline_color, scale_x, scale_y, skew_x, bevel_color,
  bevel_strength, bevel_outside, bevel_light_x, bevel_light_y, bevel_reach, shadow_passes, shadow_color, shadow_dx,
  shadow_dy, alpha_threshold, supersample, glyph_pad, y_offset, shadow_offset, ttf_line_height_delta, bevel_inner,
  bevel_shade_color, bevel_shade_strength)

template <>
struct stable_array_max_elements<font_config> {
    enum { max_elements = FONT_TYPES_MAX };
};

template <>
struct std::hash<font_config> {
    [[nodiscard]] size_t operator()(const font_config& f) const noexcept { return f.type; }
};

using font_configs_t = stable_array<font_config>;
// 1024 is enough for latin/cyrillic symbol tables; CJK packs need to pre-seed the whole
// working set (a few thousand ideographs) so the atlas is built once at startup instead of
// being rebuilt on every newly drawn character.
using font_utf8_symbols_t = svector<uint32_t, 8192>;
