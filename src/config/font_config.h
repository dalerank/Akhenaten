#pragma once

#include "core/archive.h"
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
};
ANK_CONFIG_STRUCT(font_config, type, size, bold, color, shadow_offset, line_height, letter_spacing, shared_raster,
  raster_of)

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
