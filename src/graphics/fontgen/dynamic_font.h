#pragma once

#include <cstdint>
#include <vector>
#include <variant>

#include "core/custom_span.hpp"

struct FT_FaceRec_;

namespace DynamicFont {
    struct Pixels { int value; };
    struct Points { int value; };
    using FontSize = std::variant<Pixels, Points>;

    struct FontMetrics {
        int ascender;  // Distance from baseline to top of glyph (positive value)
        int descender; // Distance from baseline to bottom of glyph (negative value)
        int height;    // Distance from baseline to the next line's baseline (ascender - descender + linegap)
    };

    struct AccentedLetter {
        uint32_t codepoint;
        uint32_t letter;
        uint32_t accent;
    };

    class Font {
    public:
        explicit Font(const char *path);
        explicit Font(span_const<uint8_t> data);
        Font(Font &&) noexcept;
        ~Font();

        void SetSize(const FontSize &size);
        uint32_t GetGlyphIndex(uint32_t codepoint) const;
        bool CanDraw(uint32_t codepoint) const;
        static const AccentedLetter* FindParts(FT_FaceRec_* face, uint32_t codepoint);

        FontMetrics GetMetrics() const;

        FT_FaceRec_ *face = nullptr;

    private:
        void SetSizeInPixels(Pixels size);
        void SetSizeInPoints(Points size);


        std::vector<uint8_t> fontData = {};
    };
}

