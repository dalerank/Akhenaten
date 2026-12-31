#include "dynamic_atlas.h"

#include "dynamic_font.h"
#include <ft2build.h>
#include <freetype/ftoutln.h>
#include <freetype/ftglyph.h>
#if __has_include(<freetype/ftsdfrend.h>)
#define AKHN_HAVE_FT_SDF 1
#include <freetype/ftsdfrend.h>
#endif

#include FT_FREETYPE_H
#include FT_SYNTHESIS_H
#include <cstdint>
#include <cmath>
#include <vector>
#include <string_view>
#include <stdexcept>
#include <algorithm>
#include <map>
#include <cassert>

#define STB_IMAGE_WRITE_IMPLEMENTATION
#define	STB_IMAGE_WRITE_STATIC
#include <stb_image_write.h>

namespace DynamicFont {
    // RAII wrapper for FreeType glyph
    class Atlas::FreeTypeGlyph {
    public:
        FreeTypeGlyph(uint32_t codepoint, FT_GlyphSlot glyphSlot) : codepoint{ codepoint } {
            assert((glyphSlot != nullptr) && "Glyph slot is null");
            assert((glyphSlot->format == FT_GLYPH_FORMAT_BITMAP) && "Glyph format must be a bitmap");

            metrics = glyphSlot->metrics;
            glyphIndex = glyphSlot->glyph_index;

            FT_Glyph genericGlyph;
            FT_Error error = FT_Get_Glyph(glyphSlot, &genericGlyph);
            assert(!error && "Failed to get a glyph");

            glyph = (FT_BitmapGlyph)genericGlyph;
        }

        ~FreeTypeGlyph() {
            FT_Done_Glyph((FT_Glyph)glyph);
        }

        FreeTypeGlyph(const FreeTypeGlyph &) = delete;
        FreeTypeGlyph &operator=(const FreeTypeGlyph &) = delete;

        FreeTypeGlyph(FreeTypeGlyph &&other) noexcept : codepoint{ other.codepoint },
            glyph{ std::exchange(other.glyph, nullptr) },
            metrics{ other.metrics },
            glyphIndex{ other.glyphIndex } {
        }
        FreeTypeGlyph &operator=(FreeTypeGlyph &&other) noexcept {
            codepoint = other.codepoint;
            glyph = std::exchange(other.glyph, nullptr);
            metrics = other.metrics;
            glyphIndex = other.glyphIndex;
            return *this;
        }

        const unsigned char &ByteAt(int x, int y) const {
            if (!owned.empty()) {
                return owned[(size_t)y * ownedWidth + x];
            }
            return Data()[y * Stride() + x];
        }

        unsigned char *Data() const {
            return glyph->bitmap.buffer;
        }

        unsigned int Width() const // in pixels
        {
            if (!owned.empty()) {
                return ownedWidth;
            }
            if (glyph->bitmap.pixel_mode == FT_PIXEL_MODE_LCD) {
                return glyph->bitmap.width / 3;
            }
            return glyph->bitmap.width;
        }
        unsigned int Height() const // in pixels
        {
            if (!owned.empty()) {
                return ownedHeight;
            }
            return glyph->bitmap.rows;
        }
        int Stride() const // in bytes
        {
            if (!owned.empty()) {
                return ownedWidth;
            }
            return glyph->bitmap.pitch;
        }
        int Channels() const {
            if (!owned.empty()) {
                return 1;
            }
            switch (glyph->bitmap.pixel_mode) {
            case FT_PIXEL_MODE_GRAY:
                return 1;
            case FT_PIXEL_MODE_LCD:
                return 3;
            case FT_PIXEL_MODE_BGRA:
                return 4;
            }

            assert(false && "Unsupported pixel mode");
            return 1;
        }

        void Pad(int right, int bottom) {
            if ((right <= 0 && bottom <= 0) || Channels() != 1) {
                return;
            }
            const int old_w = Width();
            const int old_h = Height();
            const int new_w = old_w + right;
            const int new_h = old_h + bottom;
            std::vector<unsigned char> buf((size_t)new_w * new_h, 0);
            for (int y = 0; y < old_h; ++y) {
                for (int x = 0; x < old_w; ++x) {
                    buf[(size_t)y * new_w + x] = ByteAt(x, y);
                }
            }
            owned = std::move(buf);
            ownedWidth = new_w;
            ownedHeight = new_h;
        }

        void Downsample(int factor) {
            if (factor <= 1 || glyph->bitmap.pixel_mode != FT_PIXEL_MODE_GRAY) {
                return;
            }
            const int hi_w = glyph->bitmap.width;
            const int hi_h = glyph->bitmap.rows;
            const int pitch = glyph->bitmap.pitch;
            if (hi_w <= 0 || hi_h <= 0) {
                return;
            }
            const int lo_w = (hi_w + factor - 1) / factor;
            const int lo_h = (hi_h + factor - 1) / factor;
            owned.assign((size_t)lo_w * lo_h, 0);
            ownedWidth = lo_w;
            ownedHeight = lo_h;
            const int area = factor * factor;
            for (int y = 0; y < lo_h; ++y) {
                for (int x = 0; x < lo_w; ++x) {
                    int sum = 0;
                    for (int dy = 0; dy < factor; ++dy) {
                        const int sy = y * factor + dy;
                        if (sy >= hi_h) {
                            continue;
                        }
                        for (int dx = 0; dx < factor; ++dx) {
                            const int sx = x * factor + dx;
                            if (sx >= hi_w) {
                                continue;
                            }
                            sum += glyph->bitmap.buffer[(size_t)sy * pitch + sx];
                        }
                    }
                    owned[(size_t)y * lo_w + x] = (uint8_t)((sum + area / 2) / area);
                }
            }
            metrics.horiBearingX /= factor;
            metrics.horiBearingY /= factor;
            metrics.width /= factor;
            metrics.height /= factor;
            metrics.horiAdvance /= factor;
            metrics.vertBearingX /= factor;
            metrics.vertBearingY /= factor;
            metrics.vertAdvance /= factor;
        }

        uint8_t ColorRed(int x, int y) const {
            int offset = 0;
            switch (glyph->bitmap.pixel_mode) {
            case FT_PIXEL_MODE_BGRA: offset = 2; break;
            }

            return ByteAt(x * Channels() + offset, y);
        }

        uint8_t ColorGreen(int x, int y) const {
            int offset = 0;
            switch (glyph->bitmap.pixel_mode) {
            case FT_PIXEL_MODE_LCD:
            case FT_PIXEL_MODE_BGRA: offset = 1; break;
            }
            return ByteAt(x * Channels() + offset, y);
        }
        
        uint8_t ColorBlue(int x, int y) const {
            int offset = 0;
            switch (glyph->bitmap.pixel_mode) {
            case FT_PIXEL_MODE_LCD: offset = 2; break;
            }

            return ByteAt(x * Channels() + offset, y);
        }
        
        uint8_t ColorAlpha(int x, int y) const {
            if (glyph->bitmap.pixel_mode == FT_PIXEL_MODE_BGRA) {
                return ByteAt(x * Channels() + 3, y);
            }
            if (glyph->bitmap.pixel_mode == FT_PIXEL_MODE_LCD) {
                return 255;
            }

            return ByteAt(x * Channels(), y);
        }

        int Index() const { return glyphIndex; }

    private:
        uint32_t codepoint{};
        FT_BitmapGlyph glyph{};
        FT_Glyph_Metrics metrics{};
        uint32_t glyphIndex{};
        std::vector<unsigned char> owned;
        int ownedWidth = 0;
        int ownedHeight = 0;
        friend class Atlas::Glyphs;
    };

    namespace {
        FT_Matrix StyleMatrix(const RenderStyle& style) {
            const float sx = style.scale_x > 0.f ? style.scale_x : 1.f;
            const float sy = style.scale_y > 0.f ? style.scale_y : 1.f;
            return FT_Matrix{(FT_Fixed)(sx * 65536.f), (FT_Fixed)(style.skew_x * 65536.f), 0, (FT_Fixed)(sy * 65536.f)};
        }

        void CopyOutline(const FT_Outline& from, FT_Outline& to, int firstPoint, int firstContour) {
            std::copy_n(from.points, from.n_points, to.points + firstPoint);
            std::copy_n(from.tags, from.n_points, to.tags + firstPoint);
            std::transform(from.contours, from.contours + from.n_contours, to.contours + firstContour,
              [firstPoint](auto lastPoint) { return decltype(lastPoint)(lastPoint + firstPoint); });
        }

        FT_GlyphSlot LoadAccentedLetter(FT_Face fontFace, const AccentedLetter& parts, FT_Int32 flags,
          const RenderStyle& style) {
            static FT_Outline joined{};

            FT_Load_Char(fontFace, 'o', flags);
            const FT_Pos lowercaseTop = fontFace->glyph->metrics.horiBearingY;

            FT_Load_Char(fontFace, parts.accent, flags);
            const FT_Glyph_Metrics accentMetrics = fontFace->glyph->metrics;
            FT_Glyph accentGlyph{};
            FT_Get_Glyph(fontFace->glyph, &accentGlyph);
            FT_Outline& accent = ((FT_OutlineGlyph)accentGlyph)->outline;

            FT_Load_Char(fontFace, parts.letter, flags);
            FT_GlyphSlot glyph = fontFace->glyph;
            FT_Glyph_Metrics& metrics = glyph->metrics;
            FT_Vector shift{
              metrics.horiBearingX + metrics.width / 2 - accentMetrics.horiBearingX - accentMetrics.width / 2,
              std::max<FT_Pos>(0, metrics.horiBearingY - lowercaseTop)};
            const FT_Pos top = accentMetrics.horiBearingY + shift.y;
            metrics.height += top - metrics.horiBearingY;
            metrics.horiBearingY = top;

            const FT_Matrix matrix = StyleMatrix(style);
            FT_Vector_Transform(&shift, &matrix);
            FT_Outline_Translate(&accent, shift.x, shift.y);

            FT_Outline& letter = glyph->outline;
            FT_Outline_Done(glyph->library, &joined);
            FT_Outline_New(glyph->library, letter.n_points + accent.n_points, letter.n_contours + accent.n_contours,
              &joined);
            CopyOutline(letter, joined, 0, 0);
            CopyOutline(accent, joined, letter.n_points, letter.n_contours);
            FT_Done_Glyph(accentGlyph);

            const auto letterFlags = letter.flags;
            letter = joined;
            letter.flags = letterFlags;
            glyph->glyph_index = 0;
            return glyph;
        }

        // Note: calling this function will invalidate the previous FT_GlyphSlot returned.
        FT_GlyphSlot LoadGlyphWithoutRender(FT_Face fontFace, uint32_t codepoint, const RenderStyle& style,
          bool color = false) {
            FT_Int32 flags = color ? FT_LOAD_COLOR : FT_LOAD_DEFAULT;
            if (const AccentedLetter* parts = Font::FindParts(fontFace, codepoint)) {
                return LoadAccentedLetter(fontFace, *parts, flags | FT_LOAD_NO_BITMAP, style);
            }

            FT_Error error = FT_Load_Char(fontFace, codepoint, flags);
            assert(!error && "Error: could not load and render char");

            return fontFace->glyph;
        }

        void EmboldenGlyphOutline(FT_Face fontFace, FT_GlyphSlot glyph, const RenderStyle &style) {
            if (glyph->format != FT_GLYPH_FORMAT_OUTLINE) {
                return;
            }
            if (style.embolden_x != 0 || style.embolden_y != 0) {
                FT_Outline_EmboldenXY(&glyph->outline, style.embolden_x, style.embolden_y);
                return;
            }
            if (style.bevel_color != 0) {
                return;
            }
            if (!style.bold && style.fontSize < 18) {
                return;
            }
            FT_Pos strength = fontFace->size->metrics.x_ppem * 64 / 16;
            if (style.fontSize >= 18) {
                // Mostly-horizontal embolden keeps the counters open so the bevel rim sits next to a solid core
                strength = strength * 3 / 2;
                FT_Outline_EmboldenXY(&glyph->outline, strength, strength / 8);
            } else {
                FT_Outline_Embolden(&glyph->outline, strength);
            }
        }

        FT_GlyphSlot LoadGlyphWithGrayscaleRender(FT_Face fontFace, uint32_t codepoint, const RenderStyle &style) {
            auto glyph = LoadGlyphWithoutRender(fontFace, codepoint, style, false);
            EmboldenGlyphOutline(fontFace, glyph, style);

            FT_Error error = FT_Render_Glyph(glyph, FT_RENDER_MODE_NORMAL);            
            assert(!error && "Error: could not load and render char");

            return glyph;
        }

        FT_GlyphSlot LoadGlyphWithColorRender(FT_Face fontFace, uint32_t codepoint, const RenderStyle &style) {
            auto glyph = LoadGlyphWithoutRender(fontFace, codepoint, style, true);
            EmboldenGlyphOutline(fontFace, glyph, style);

            FT_Error error = FT_Render_Glyph(glyph, FT_RENDER_MODE_NORMAL);
            assert(!error && "Error: could not load and render char");
            return glyph;
        }

        FT_GlyphSlot LoadGlyphWithSdfRender(FT_Face fontFace, uint32_t codepoint, const RenderStyle &style) {
#ifdef AKHN_HAVE_FT_SDF
            // Use bsdf renderer instead of sdf renderer.
            // See: https://freetype.org/freetype2/docs/reference/ft2-base_interface.html#ft_render_mode
            // First I need to render the glyph with normal mode, then render it with sdf mode.
            auto glyph = LoadGlyphWithGrayscaleRender(fontFace, codepoint, style);

            // But the bsdf renderer cannot handle the glyph with zero width or height (e.g. space).
            // It is a result of a bug in FreeType. It is already fixed on master branch. (86d0ca24)
            // In the future the `bool isGlyphEmpty` check will not be needed.
            FT_Error error{};
            bool isGlyphEmpty = glyph->bitmap.width == 0 || glyph->bitmap.rows == 0;
            if (!isGlyphEmpty)
                error = FT_Render_Glyph(glyph, FT_RENDER_MODE_SDF);
            assert(!error && "Error: could not load and render char");
            return glyph;
#else
            // Fallback to grayscale render when SDF renderer is unavailable
            return LoadGlyphWithGrayscaleRender(fontFace, codepoint, style);
#endif
        }

        FT_GlyphSlot LoadGlyphWithSubpixelRender(FT_Face fontFace, uint32_t codepoint) {
            auto glyphNormal = LoadGlyphWithoutRender(fontFace, codepoint, RenderStyle{});
            auto normalWidth = glyphNormal->bitmap.width;

            FT_Load_Char(fontFace, codepoint, FT_LOAD_DEFAULT);
            FT_Render_Glyph(fontFace->glyph, FT_RENDER_MODE_LCD);

            auto &glyph = fontFace->glyph;

            return fontFace->glyph;
        }

        Atlas::FreeTypeGlyph LoadGlyph(FT_Face fontFace, uint32_t codepoint, RenderMode mode, const RenderStyle &style) {
            switch (mode) {
            case RenderMode::DEFAULT:
                return Atlas::FreeTypeGlyph{ codepoint, LoadGlyphWithGrayscaleRender(fontFace, codepoint, style) };
            case RenderMode::COLOR:
                return Atlas::FreeTypeGlyph{ codepoint, LoadGlyphWithColorRender(fontFace, codepoint, style) };
            case RenderMode::SDF:
                return Atlas::FreeTypeGlyph{ codepoint, LoadGlyphWithSdfRender(fontFace, codepoint, style) };
            case RenderMode::LCD:
                return Atlas::FreeTypeGlyph{ codepoint, LoadGlyphWithSubpixelRender(fontFace, codepoint) };
            default:
                assert(false && "Unsupported render mode");
                return Atlas::FreeTypeGlyph{ codepoint, LoadGlyphWithGrayscaleRender(fontFace, codepoint, style) };
            }
        }

        std::vector<Atlas::FreeTypeGlyph> LoadAllGlyphs(FT_Face fontFace, const Charset &charset, RenderMode mode, const RenderStyle &style) {
            const float sx = style.scale_x > 0.f ? style.scale_x : 1.f;
            const float sy = style.scale_y > 0.f ? style.scale_y : 1.f;
            if (std::fabs(sx - 1.f) > 0.001f || std::fabs(sy - 1.f) > 0.001f || std::fabs(style.skew_x) > 0.001f) {
                FT_Matrix matrix = StyleMatrix(style);
                FT_Set_Transform(fontFace, &matrix, nullptr);
            }
            std::vector<Atlas::FreeTypeGlyph> allGlyphs;
            allGlyphs.reserve(charset.Size());
            for (uint32_t codepoint : charset.Codepoints()) {
                allGlyphs.push_back(LoadGlyph(fontFace, codepoint, mode, style));
            }
            FT_Set_Transform(fontFace, nullptr, nullptr);

            return allGlyphs;
        }

        /**
        * Try to fill all glyphs into the atlas with the given size.
        * Return true if all glyphs can fit into the atlas.
        *
        * @param ftGlyphs - FreeType glyphs to be placed into the atlas.
        * @param atlasSize - Size of the atlas in pixels.
        * @param padding - Padding between glyphs in pixels.
        *
        * @return True if all glyphs can fit into the atlas, false otherwise.
        */
        bool IsAtlasSizeEnough(const std::vector<Atlas::FreeTypeGlyph> &ftGlyphs, unsigned int atlasSize, int padding) {
            int x = 0;
            int y = 0;
            unsigned int maxHeight = 0;
            for (const auto &glyph : ftGlyphs) {
                unsigned int glyphWidth = glyph.Width() + padding * 2;
                unsigned int glyphHeight = glyph.Height() + padding * 2;

                maxHeight = std::max(maxHeight, glyphHeight);
                if (x + glyphWidth > atlasSize) // Next row
                {
                    x = 0;
                    y += static_cast<int>(maxHeight);
                    maxHeight = glyphHeight;
                }
                if (y + glyphHeight > atlasSize) {
                    return false;
                }
                x += static_cast<int>(glyphWidth);
            }
            return true;
        }

        /**
        * Get the smallest atlas size that can fit all glyphs.
        *
        * @param glyphsMetrics - Metrics of the glyphs to be placed into the atlas.
        * @param padding - Padding between glyphs in pixels.
        *
        * @return The smallest atlas size in pixels that can fit all glyphs.
        *         The atlas size is always a square with the power of 2.
        */
        Size GetAtlasSize(const std::vector<Atlas::FreeTypeGlyph> &glyphsMetrics, int padding, bool fit) {
            int atlasSize = 8; // Start with 128x128
            if (fit) {
                auto &glyph = glyphsMetrics.front();
                return Size{ int(glyph.Width()) + padding * 2, int(glyph.Height()) + padding * 2 };
            } else {
                while (!IsAtlasSizeEnough(glyphsMetrics, atlasSize, padding)) {
                    atlasSize *= 2;
                }
            }

            return Size{ atlasSize, atlasSize };
        }

        Atlas::Bitmap BuildAtlasBitmap(
            Atlas::Glyphs &glyphs, const std::vector<Atlas::FreeTypeGlyph> &ftGlyphs, Size atlasSize, int padding, int channels, uint8_t *colors, const RenderStyle &style, int shadowOffset) {
            Atlas::Bitmap bitmap(atlasSize.width, atlasSize.height, channels);

            int atlasX = 0;
            int atlasY = 0;
            int maxHeight = 0;
            for (const auto &glyph : ftGlyphs) {
                unsigned int glyphWidth = glyph.Width();
                unsigned int glyphHeight = glyph.Height();

                int glyphWidthPadding = static_cast<int>(glyphWidth) + padding * 2 + shadowOffset;
                int glyphHeightPadding = static_cast<int>(glyphHeight) + padding * 2 + shadowOffset;

                maxHeight = std::max(maxHeight, glyphHeightPadding);
                // If we are out of atlas bounds, go to the next line
                if (atlasX + glyphWidthPadding * channels > atlasSize.width * channels) {
                    atlasX = 0;
                    atlasY += maxHeight;
                    maxHeight = glyphHeightPadding;
                }

                // Copy glyph bitmap to atlas bitmap
                int glyphXPosInBitmap = atlasX / channels + padding; // in pixels
                int glyphYPosInBitmap = atlasY + padding;

                bitmap.Draw(glyphXPosInBitmap, glyphYPosInBitmap, glyph, colors, style, shadowOffset);
                glyphs.Add(glyphXPosInBitmap, glyphYPosInBitmap, glyph);

                atlasX += glyphWidthPadding * channels;
            }

            return bitmap;
        }

        Charset GetFullCharsetFilled(Font &font) {
            Charset charset;
            charset.AddCodepoint(0xFFFF); // Add unknown glyph. It will have index 0.

            FT_UInt nextGlyphIndex;
            FT_ULong codepoint = FT_Get_First_Char(font.face, &nextGlyphIndex);

            while (nextGlyphIndex != 0) {
                charset.AddCodepoint(static_cast<uint32_t>(codepoint));
                codepoint = FT_Get_Next_Char(font.face, codepoint, &nextGlyphIndex);
            }

            return charset;
        }

        int GetChannels(RenderMode mode) {
            switch (mode) {
            case RenderMode::DEFAULT: return 1;
            case RenderMode::COLOR: return 4;
            case RenderMode::SDF: return 1;
            case RenderMode::LCD: return 3;
            default: 
                assert(false && "Unknown render mode");
                return 1;
            }
        }
    } // namespace

    void Atlas::Glyphs::Add(int bitmapX, int bitmapY, const FreeTypeGlyph &ftGlyph) {
        Glyph glyph;

        glyph.codepoint = ftGlyph.codepoint;
        glyph.glyphIndex = ftGlyph.glyphIndex;
        glyph.x = bitmapX;
        glyph.y = bitmapY;
        glyph.width = ftGlyph.Width();
        glyph.height = ftGlyph.Height();
        glyph.bearingX = (int)(ftGlyph.metrics.horiBearingX / 64);
        glyph.bearingY = (int)(ftGlyph.metrics.horiBearingY / 64);

        m_Glyphs[ftGlyph.glyphIndex] = glyph;
    }

    const Glyph &Atlas::Glyphs::GetGlyphByCodepoint(uint32_t codepoint) const {
        return GetGlyphByIndex(m_Font->GetGlyphIndex(codepoint));
    }

    const Glyph &Atlas::Glyphs::GetGlyphByIndex(uint32_t index) const {
        auto it = m_Glyphs.find(index);
        return (it != m_Glyphs.end()) ? it->second : m_Glyphs.at(m_UnknownGlyphIndex);
    }

    void Atlas::Glyphs::SetUnknownGlyph(uint32_t codepoint) const {
        auto index = m_Font->GetGlyphIndex(codepoint);
        SetUnknownGlyphIndex(index);
    }

    const Glyph &Atlas::Glyphs::GetUnknownGlyph() const {
        return GetGlyphByIndex(m_UnknownGlyphIndex);
    }

    void Atlas::Glyphs::SetUnknownGlyphIndex(uint32_t index) const {
        auto it = m_Glyphs.find(index);
        if (it != m_Glyphs.end()) {
            m_UnknownGlyphIndex = index;
        }
    }

    Atlas::Bitmap::Bitmap(unsigned int width, unsigned int height, unsigned int channels)
        : m_Width(width), m_Height(height), m_Channels(channels) {
        m_Data.resize(width * height * channels);

        int fillColor = Channels() > 1 ? 0 : 255;
        std::fill(m_Data.begin(), m_Data.end(), fillColor);
    }

    void DrawRGBA(std::vector<uint8_t> &data, const Atlas::FreeTypeGlyph &glyph, size_t atlasIdx, int glyphX, int glyphY, uint8_t *color, const RenderStyle &style) {
        const int fontSize = style.fontSize;
        assert(glyph.Channels() == 4 || glyph.Channels() == 1);
        uint8_t r = glyph.ColorRed(glyphX, glyphY);
        uint8_t g = glyph.ColorGreen(glyphX, glyphY);
        uint8_t b = glyph.ColorBlue(glyphX, glyphY);
        uint8_t a = glyph.ColorAlpha(glyphX, glyphY);
        if (style.alpha_threshold > 0) {
            a = (a >= style.alpha_threshold) ? 255 : 0;
        }
        uint8_t out_a = a;

        if (glyph.Channels() == 1) {
            // For grayscale glyphs, the alpha is the coverage
            // If color is specified, apply it with the alpha from the glyph
            if (color && color[3] > 0) {
                // Interpolate RGB from black to the target color by alpha so the AA
                // edges blend without a halo. Small fonts get a gamma lift, larger
                // fonts a contrast stretch to mimic the hard-edged 1-bit originals.
                float alpha_normalized = a / 255.0f;
                float color_factor;
                if (fontSize <= 12) {
                    color_factor = std::pow(alpha_normalized, 1.0f / 3.0f);
                } else {
                    color_factor = alpha_normalized * 1.6f - 0.3f;
                    color_factor = std::clamp(color_factor, 0.0f, 1.0f);
                }
                if (style.bevel_color != 0) {
                    const uint8_t bevel_r = (uint8_t)((style.bevel_color >> 16) & 0xff);
                    const uint8_t bevel_g = (uint8_t)((style.bevel_color >> 8) & 0xff);
                    const uint8_t bevel_b = (uint8_t)((style.bevel_color >> 0) & 0xff);
                    const float bevel_gain = style.bevel_strength > 0.f ? style.bevel_strength : 3.2f;
                    const float shade_gain = style.bevel_shade_strength > 0.f ? style.bevel_shade_strength : 0.f;
                    const uint8_t shade_r = (uint8_t)((style.bevel_shade_color >> 16) & 0xff);
                    const uint8_t shade_g = (uint8_t)((style.bevel_shade_color >> 8) & 0xff);
                    const uint8_t shade_b = (uint8_t)((style.bevel_shade_color >> 0) & 0xff);
                    const bool inner_only = style.bevel_inner != 0;
                    const bool outside_only = style.bevel_outside != 0;
                    // Directional-light bevel (light from the bottom-right): the coverage
                    // is treated as a heightmap, lit edges blend toward the highlight and
                    // unlit edges toward the shade colour.
                    auto samp = [&](int x, int y) -> float {
                        if (x < 0 || y < 0 || x >= (int)glyph.Width() || y >= (int)glyph.Height()) return 0.0f;
                        return glyph.ColorAlpha(x, y) / 255.0f;
                    };
                    const int reach = style.bevel_reach > 0 ? style.bevel_reach : 1;
                    auto side_samp = [&](int dx, int dy) -> float {
                        float best = 0.0f;
                        for (int i = 1; i <= reach; ++i) {
                            best = std::max(best, samp(glyphX + dx * i, glyphY + dy * i));
                        }
                        return best;
                    };
                    float gx = (side_samp(1, 0) - side_samp(-1, 0)) * 0.5f;
                    float gy = (side_samp(0, 1) - side_samp(0, -1)) * 0.5f;
                    constexpr float kFlat = 1.35f;
                    float nx = -gx;
                    float ny = -gy;
                    float nz = kFlat;
                    float nlen = std::sqrt(nx * nx + ny * ny + nz * nz);
                    nx /= nlen;
                    ny /= nlen;
                    nz /= nlen;
                    const float kLx = style.bevel_light_x > 0.f ? style.bevel_light_x : 0.55f;
                    const float kLy = style.bevel_light_y > 0.f ? style.bevel_light_y : 0.70f;
                    constexpr float kLz = 0.30f;
                    float llen = std::sqrt(kLx * kLx + kLy * kLy + kLz * kLz);
                    float lx = kLx / llen, ly = kLy / llen, lz = kLz / llen;
                    const float ndl = (nx * lx + ny * ly + nz * lz);
                    float bright = ndl - lz;
                    float coverage = a / 255.0f;
                    float cr = color[0], cg = color[1], cb = color[2];
                    if (a > 0 && bright <= 0.0f && shade_gain > 0.0f && style.bevel_shade_color != 0) {
                        const float shade = std::min(1.0f, (lz - ndl) * shade_gain);
                        cr = color[0] + (shade_r - color[0]) * shade;
                        cg = color[1] + (shade_g - color[1]) * shade;
                        cb = color[2] + (shade_b - color[2]) * shade;
                    }
                    if (bright <= 0.0f) {
                        bright = 0.0f;
                    }
                    bright *= bevel_gain;
                    if (bright > 1.0f) {
                        bright = 1.0f;
                    }
                    // Only the outer silhouette is lit: ink a few pixels away on the lit
                    // side means an inner counter wall, which stays dark in the original.
                    if (bright > 0.0f && nx > 0.2f) {
                        for (int dx = 2; dx <= 5; ++dx) {
                            if (samp(glyphX + dx, glyphY) > 0.3f) {
                                bright = 0.0f;
                                break;
                            }
                        }
                    }
                    if (bright > 0.0f && ny > 0.2f) {
                        for (int dy = 2; dy <= 5; ++dy) {
                            if (samp(glyphX, glyphY + dy) > 0.3f) {
                                bright = 0.0f;
                                break;
                            }
                        }
                    }
                    if (outside_only) {
                        if (a > 0) {
                            coverage = a / 255.0f;
                        } else if (bright > 0.0f) {
                            cr = bevel_r;
                            cg = bevel_g;
                            cb = bevel_b;
                            coverage = std::min(1.0f, bright * 1.4f);
                        } else {
                            coverage = 0.0f;
                        }
                    } else {
                        if (bright > 0.0f) {
                            cr = color[0] + (bevel_r - color[0]) * bright;
                            cg = color[1] + (bevel_g - color[1]) * bright;
                            cb = color[2] + (bevel_b - color[2]) * bright;
                            if (!inner_only) {
                                coverage = std::max(coverage, std::min(1.0f, 0.6f + 0.5f * bright));
                            }
                        }
                        if (inner_only && a == 0) {
                            coverage = 0.0f;
                        }
                    }
                    // Texture blend mode is premultiplied alpha: RGB must be scaled by coverage.
                    r = static_cast<uint8_t>(std::clamp(cr * coverage, 0.0f, 255.0f));
                    g = static_cast<uint8_t>(std::clamp(cg * coverage, 0.0f, 255.0f));
                    b = static_cast<uint8_t>(std::clamp(cb * coverage, 0.0f, 255.0f));
                    out_a = static_cast<uint8_t>(std::clamp(coverage, 0.0f, 1.0f) * 255.0f);
                } else if (fontSize >= 18) {
                    // Legacy auto-bevel kept byte-for-byte for styles that do not opt in
                    // through font_config::bevel_color.
                    auto samp = [&](int x, int y) -> float {
                        if (x < 0 || y < 0 || x >= (int)glyph.Width() || y >= (int)glyph.Height()) return 0.0f;
                        return glyph.ColorAlpha(x, y) / 255.0f;
                    };
                    float gx = (samp(glyphX + 1, glyphY) - samp(glyphX - 1, glyphY)) * 0.5f;
                    float gy = (samp(glyphX, glyphY + 1) - samp(glyphX, glyphY - 1)) * 0.5f;
                    constexpr float kFlat = 1.35f;
                    float nx = -gx;
                    float ny = -gy;
                    float nz = kFlat;
                    float nlen = std::sqrt(nx * nx + ny * ny + nz * nz);
                    nx /= nlen;
                    ny /= nlen;
                    nz /= nlen;
                    constexpr float kLx = 0.55f, kLy = 0.70f, kLz = 0.30f;
                    float llen = std::sqrt(kLx * kLx + kLy * kLy + kLz * kLz);
                    float lx = kLx / llen, ly = kLy / llen, lz = kLz / llen;
                    float bright = (nx * lx + ny * ly + nz * lz) - lz;
                    if (bright <= 0.0f) {
                        bright = 0.0f;
                    }
                    bright *= 3.2f;
                    if (bright > 1.0f) {
                        bright = 1.0f;
                    }
                    if (bright > 0.0f && nx > 0.2f) {
                        for (int dx = 2; dx <= 5; ++dx) {
                            if (samp(glyphX + dx, glyphY) > 0.3f) {
                                bright = 0.0f;
                                break;
                            }
                        }
                    }
                    if (bright > 0.0f && ny > 0.2f) {
                        for (int dy = 2; dy <= 5; ++dy) {
                            if (samp(glyphX, glyphY + dy) > 0.3f) {
                                bright = 0.0f;
                                break;
                            }
                        }
                    }
                    if (bright > 0.0f) {
                        r = static_cast<uint8_t>(color[0] + (255.0f - color[0]) * bright);
                        g = static_cast<uint8_t>(color[1] + (206.0f - color[1]) * bright);
                        b = static_cast<uint8_t>(color[2] + (165.0f - color[2]) * bright);
                        out_a = static_cast<uint8_t>(std::max(a / 255.0f, 0.35f + 0.65f * bright) * 255.0f);
                    } else {
                        r = static_cast<uint8_t>(color[0] * color_factor);
                        g = static_cast<uint8_t>(color[1] * color_factor);
                        b = static_cast<uint8_t>(color[2] * color_factor);
                    }
                } else {
                    r = static_cast<uint8_t>(color[0] * color_factor);
                    g = static_cast<uint8_t>(color[1] * color_factor);
                    b = static_cast<uint8_t>(color[2] * color_factor);
                }
            } else {
                // No color specified, invert to get white text
                r = 255 - r;
                g = 255 - g;
                b = 255 - b;
            }
        } else {
            // For color glyphs (e.g., emoji), use as-is or apply color override
            if (color && color[3] > 0) {
                float alpha_normalized = a / 255.0f;
                float color_factor = alpha_normalized;
                r = static_cast<uint8_t>(color[0] * color_factor);
                g = static_cast<uint8_t>(color[1] * color_factor);
                b = static_cast<uint8_t>(color[2] * color_factor);
            }
        }

        data[atlasIdx + 0] = r;
        data[atlasIdx + 1] = g;
        data[atlasIdx + 2] = b;
        data[atlasIdx + 3] = out_a;
    }

    void DrawGray(std::vector<uint8_t> &data, const Atlas::FreeTypeGlyph &glyph, size_t atlasIdx, int glyphX, int glyphY) {
        assert(glyph.Channels() == 1);
        uint8_t gray = glyph.ByteAt(glyphX, glyphY);
        data[atlasIdx] = 255 - gray;
    }

    void DrawRGB(std::vector<uint8_t> &data, const Atlas::FreeTypeGlyph &glyph, size_t atlasIdx, int glyphX, int glyphY) {
        assert(glyph.Channels() == 3);
        data[atlasIdx + 0] = glyph.ColorRed(glyphX, glyphY);
        data[atlasIdx + 1] = glyph.ColorGreen(glyphX, glyphY);
        data[atlasIdx + 2] = glyph.ColorBlue(glyphX, glyphY);
    }

    void Atlas::Bitmap::Draw(int x, int y, const Atlas::FreeTypeGlyph &glyph, uint8_t *colors, const RenderStyle &style, int shadowOffset) {
        int bitmapWidth = Width();
        int bitmapChannels = Channels();

        unsigned int glyphHeight = glyph.Height();
        unsigned int glyphWidth = glyph.Width();
        int glyphChannels = glyph.Channels();

        // Draw shadow first (if shadowOffset > 0)
        if (shadowOffset > 0 && bitmapChannels == 4) {
            uint8_t shadowColor[4] = { 0, 0, 0, 128 }; // Semi-transparent black shadow
            for (unsigned int glyphY = 0; glyphY < glyphHeight; ++glyphY) {
                unsigned int atlasBitmapRow = (y + glyphY + shadowOffset) * bitmapWidth * bitmapChannels;
                for (unsigned int glyphX = 0; glyphX < glyphWidth; ++glyphX) {
                    unsigned int atlasBitmapIndex = atlasBitmapRow + (x + shadowOffset) * bitmapChannels + glyphX * bitmapChannels;
                    // Draw shadow with reduced alpha
                    uint8_t glyphAlpha = glyph.ByteAt(glyphX, glyphY);
                    if (glyphAlpha > 0) {
                        uint8_t shadowAlpha = (glyphAlpha * shadowColor[3]) / 255;
                        m_Data[atlasBitmapIndex + 0] = shadowColor[0];
                        m_Data[atlasBitmapIndex + 1] = shadowColor[1];
                        m_Data[atlasBitmapIndex + 2] = shadowColor[2];
                        m_Data[atlasBitmapIndex + 3] = std::max(m_Data[atlasBitmapIndex + 3], shadowAlpha);
                    }
                }
            }
        }

        // Copy glyph bitmap to atlas bitmap (main glyph on top of shadow)
        for (unsigned int glyphY = 0; glyphY < glyphHeight; ++glyphY) {
            unsigned int atlasBitmapRow = (y + glyphY) * bitmapWidth * bitmapChannels;
            for (unsigned int glyphX = 0; glyphX < glyphWidth; ++glyphX) {
                unsigned int atlasBitmapIndex = atlasBitmapRow + x * bitmapChannels + glyphX * bitmapChannels;
                switch (bitmapChannels) {
                case 1:
                    DrawGray(m_Data, glyph, atlasBitmapIndex, glyphX, glyphY);
                    break;
                case 3:
                    DrawRGB(m_Data, glyph, atlasBitmapIndex, glyphX, glyphY);
                    break;
                case 4:
                    DrawRGBA(m_Data, glyph, atlasBitmapIndex, glyphX, glyphY, colors, style);
                    break;
                default:
                    assert(false && "Unsupported number of channels");
                }
            }
        }
    }

    Atlas::Atlas(const std::string &fontPath, int fontSize, const Charset &charset, RenderMode mode, int padding, bool fit, uint8_t *colors, const RenderStyle &style, int shadowOffset)
        : m_Font(std::make_shared<Font>(fontPath.c_str())), m_Glyphs(m_Font), m_ShadowOffset(shadowOffset), m_FontSize(fontSize) {
        m_Font->SetSize(Pixels{ fontSize });
        if (colors) {
            m_Color[0] = colors[0];
            m_Color[1] = colors[1];
            m_Color[2] = colors[2];
            m_Color[3] = colors[3];
        }
        InitializeAtlas(charset, mode, padding, fit, style, shadowOffset);
    }

    Atlas::Atlas(span_const<uint8_t> fontData, int fontSize, const Charset &charset, RenderMode mode, int padding, bool fit, uint8_t *colors, const RenderStyle &style, int shadowOffset)
        : m_Font(std::make_shared<Font>(fontData)), m_Glyphs(m_Font), m_ShadowOffset(shadowOffset), m_FontSize(fontSize) {
        m_Font->SetSize(Pixels{ fontSize });
        if (colors) {
            m_Color[0] = colors[0];
            m_Color[1] = colors[1];
            m_Color[2] = colors[2];
            m_Color[3] = colors[3];
        }
        InitializeAtlas(charset, mode, padding, fit, style, shadowOffset);
    }

    void Atlas::InitializeAtlas(const Charset &charset, RenderMode mode, int padding, bool fit, const RenderStyle &style, int shadowOffset) {
        const Charset filledCharset = charset.IsFull() ? GetFullCharsetFilled(*m_Font) : charset;

        std::vector<Atlas::FreeTypeGlyph> ftGlyphs;
        const int ss = style.supersample > 1 ? style.supersample : 1;
        if (ss > 1) {
            RenderStyle loadStyle = style;
            loadStyle.embolden_x = style.embolden_x * ss;
            loadStyle.embolden_y = style.embolden_y * ss;
            m_Font->SetSize(Pixels{ style.fontSize * ss });
            ftGlyphs = LoadAllGlyphs(m_Font->face, filledCharset, mode, loadStyle);
            for (auto &glyph : ftGlyphs) {
                glyph.Downsample(ss);
            }
            m_Font->SetSize(Pixels{ style.fontSize });
        } else {
            ftGlyphs = LoadAllGlyphs(m_Font->face, filledCharset, mode, style);
        }
        if (style.glyph_pad > 0) {
            for (auto &glyph : ftGlyphs) {
                glyph.Pad(style.glyph_pad, style.glyph_pad);
            }
        }
        auto atlasSize = GetAtlasSize(ftGlyphs, padding + shadowOffset, fit);

        auto bitmap = BuildAtlasBitmap(m_Glyphs, ftGlyphs, atlasSize, padding, GetChannels(mode), m_Color[3] ? m_Color : nullptr, style, shadowOffset);
        this->m_Bitmap = std::move(bitmap);

        InitializeDefaultGlyphIndex();
    }

    void Atlas::InitializeDefaultGlyphIndex() {
        if (m_Glyphs.Empty()) {
            assert(false && "Error: cannot set default glyph in empty atlas");
        }

        m_Glyphs.SetUnknownGlyphIndex(m_Glyphs.Data().begin()->first); // Set first glyph as default
        m_Glyphs.SetUnknownGlyphIndex(0); // Try to set 'undefined character code' as default
        m_Glyphs.SetUnknownGlyph(0xFFFD); // Try to set 'unicode replacement character' as default
    }

    void Atlas::SaveToFile(const vfs::path &path) const {
        const int channels = m_Bitmap.Channels();
        const int width = static_cast<int>(m_Bitmap.Width());
        const int height = static_cast<int>(m_Bitmap.Height());

        if (path.ends_with(".png")) {
            stbi_write_png(path.c_str(), width, height, channels, m_Bitmap.Data().data(), 0);
        } else if (path.ends_with(".bmp")) {
            stbi_write_bmp(path.c_str(), width, height, channels, m_Bitmap.Data().data());
        } else {
            assert(false && "Error: unsupported file format");
        }
    }
}

