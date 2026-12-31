#pragma once

#include "config/font_config.h"
#include "core/vec2i.h"
#include "core/vfs/vfs.h"

#include <cstdint>
#include <memory>
#include <vector>

struct font_glyph_bitmap {
    int width = 0;
    int height = 0;
    std::vector<uint32_t> pixels;
    vec2i bearing;
};

class font_rasterizer {
public:
    virtual ~font_rasterizer() = default;
    virtual bool rasterize(const font_config& cfg, uint32_t codepoint, font_glyph_bitmap& out) = 0;
};

std::unique_ptr<font_rasterizer> font_rasterizer_glcd();
std::unique_ptr<font_rasterizer> font_rasterizer_ttf_file(vfs::path font);
std::unique_ptr<font_rasterizer> font_rasterizer_ttf_bytes(std::vector<uint8_t> bytes);
std::unique_ptr<font_rasterizer> font_rasterizer_ttf_android(vfs::path font, bool required);
