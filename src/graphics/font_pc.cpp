#include "graphics/font_raster.h"

#include "core/custom_span.hpp"
#include "core/log.h"
#include "graphics/font.h"
#include "fontgen/dynamic_atlas.h"

#include <cstring>
#include <string>

namespace {
    class ttf_rasterizer : public font_rasterizer {
    public:
        explicit ttf_rasterizer(std::string path) : _path(std::move(path)) {}

        explicit ttf_rasterizer(std::vector<uint8_t> bytes) : _bytes(std::move(bytes)), _memory(true) {}

        bool rasterize(const font_config& cfg, uint32_t codepoint, font_glyph_bitmap& out) override {
            DynamicFont::Charset charset;
            charset.AddCodepoint(codepoint);

            // Aliased styles reuse another style's atlas, so every raster is baked white and
            // recoloured per style by painter::img_letter().
            const uint32_t bake_color = fonts().use_shared_rasters() ? 0xffffffffu : cfg.color;
            uint8_t colors[4] = {uint8_t((bake_color >> 16) & 0xff), uint8_t((bake_color >> 8) & 0xff),
              uint8_t((bake_color >> 0) & 0xff), uint8_t((bake_color >> 24) & 0xff)};

            DynamicFont::RenderStyle style;
            style.bold = cfg.bold;
            style.fontSize = cfg.size;
            style.embolden_x = cfg.embolden_x;
            style.embolden_y = cfg.embolden_y;
            style.scale_x = cfg.scale_x;
            style.scale_y = cfg.scale_y;
            style.bevel_color = cfg.bevel_color;
            style.bevel_strength = cfg.bevel_strength;
            style.alpha_threshold = cfg.alpha_threshold;
            style.bevel_shade_color = cfg.bevel_shade_color;
            style.bevel_shade_strength = cfg.bevel_shade_strength;
            style.bevel_inner = cfg.bevel_inner;
            style.bevel_light_x = cfg.bevel_light_x;
            style.bevel_light_y = cfg.bevel_light_y;
            style.supersample = cfg.supersample;
            style.skew_x = cfg.skew_x;
            style.bevel_outside = cfg.bevel_outside;
            style.glyph_pad = cfg.glyph_pad;
            style.bevel_reach = cfg.bevel_reach;

            if (_memory) {
                DynamicFont::Atlas atlas(make_span(_bytes), cfg.size, charset, DynamicFont::RenderMode::COLOR, 0, true,
                  colors, style, cfg.shadow_offset);
                return copy_glyph(atlas, codepoint, out);
            } else {
                // padding=0, fit=true to create bitmaps with exact glyph dimensions
                DynamicFont::Atlas atlas(_path, cfg.size, charset, DynamicFont::RenderMode::COLOR, 0, true, colors,
                  style, cfg.shadow_offset);
                return copy_glyph(atlas, codepoint, out);
            }
        }

    private:
        static bool copy_glyph(const DynamicFont::Atlas& atlas, uint32_t codepoint, font_glyph_bitmap& out) {
            const auto& bitmap = atlas.GetBitmap();
            out.width = (int)bitmap.Width();
            out.height = (int)bitmap.Height();
            out.pixels.resize((size_t)out.width * (size_t)out.height);
            memcpy(out.pixels.data(), bitmap.Data().data(), out.pixels.size() * sizeof(uint32_t));
            const auto& glyph = atlas.GetGlyphs().GetGlyphByIndex(0);
            out.bearing = {glyph.bearingX, glyph.bearingY};
            return atlas.GetFont()->CanDraw(codepoint);
        }

        std::string _path;
        std::vector<uint8_t> _bytes;
        bool _memory = false;
    };
} // namespace

std::unique_ptr<font_rasterizer> font_rasterizer_ttf_bytes(std::vector<uint8_t> bytes) {
    return std::make_unique<ttf_rasterizer>(std::move(bytes));
}

std::unique_ptr<font_rasterizer> font_rasterizer_ttf_file(vfs::path font) {
    vfs::path resolved_font_path = font.resolve();
    if (!vfs::file_exists(resolved_font_path)) {
        logs::warn("font: TTF not found: %s", resolved_font_path.c_str());
        return nullptr;
    }
    return std::make_unique<ttf_rasterizer>(std::string(resolved_font_path.c_str()));
}
