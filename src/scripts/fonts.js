log_info("akhenaten: font tables started")

font_tables {
    definitions: [
        { font: FONT_SMALL_PLAIN, image_offset: 0, multibyte_image_offset: 0, space_width: 6, letter_spacing: 1, line_height: 11, tint: COLOR_FONT_PLAIN, hint: "small plain" }
        { font: FONT_NORMAL_BLACK_ON_LIGHT, image_offset: 134, multibyte_image_offset: 0, space_width: 6, letter_spacing: 0, line_height: 11, tint: COLOR_MASK_NONE, hint: "normal black on light" }
        { font: FONT_NORMAL_WHITE_ON_DARK, image_offset: 268, multibyte_image_offset: 0, space_width: 6, letter_spacing: 0, line_height: 11, tint: COLOR_MASK_NONE, shadow_color: COLOR_FONT_SHADOW, shadow_offset: { x: -1, y: -1 }, bitmap_shadow_passes: 0, ttf_shadow_passes: 1, hint: "normal white on dark; the original bitmaps bake a dark top-left shadow next to each stroke, TTF glyphs draw it" }
        { font: FONT_NORMAL_YELLOW, image_offset: 402, multibyte_image_offset: 0, space_width: 6, letter_spacing: 0, line_height: 11, tint: COLOR_MASK_NONE, shadow_color: COLOR_FONT_SHADOW, shadow_offset: { x: -1, y: -1 }, bitmap_shadow_passes: 0, ttf_shadow_passes: 1, hint: "normal yellow; the original bitmaps bake a dark top-left shadow next to each stroke, TTF glyphs draw it" }
        { font: FONT_NORMAL_BLUE, image_offset: 536, multibyte_image_offset: 0, space_width: 8, letter_spacing: 1, line_height: 11, tint: COLOR_MASK_NONE, hint: "normal blue" }
        { font: FONT_LARGE_BLACK_ON_LIGHT, image_offset: 670, multibyte_image_offset: 0, space_width: 8, letter_spacing: 0, line_height: 23, tint: COLOR_MASK_NONE, hint: "large black on light" }
        { font: FONT_LARGE_BLACK_ON_DARK, image_offset: 804, multibyte_image_offset: 0, space_width: 8, letter_spacing: 0, line_height: 23, tint: COLOR_MASK_NONE, hint: "large black on dark" }
        { font: FONT_SMALL_OUTLINED, image_offset: 938, multibyte_image_offset: 0, space_width: 2, letter_spacing: -1, line_height: 11, tint: COLOR_FONT_PLAIN, hint: "small outlined" }
        { font: FONT_NORMAL_BLACK_ON_DARK, image_offset: 1072, multibyte_image_offset: 0, space_width: 6, letter_spacing: 0, line_height: 11, tint: COLOR_MASK_NONE, hint: "normal black on dark" }
        { font: FONT_SMALL_SHADED, image_offset: 1206, multibyte_image_offset: 0, space_width: 6, letter_spacing: 2, line_height: 11, tint: COLOR_FONT_PLAIN, shadow_color: COLOR_BLACK, shadow_offset: { x: 1, y: 1 }, bitmap_shadow_passes: 1, ttf_shadow_passes: 3, hint: "small shaded; thin antialiased TTF glyphs wash a single black pass out, three passes match the opaque 1-bit bitmap shadow" }
        { font: FONT_MENU_BLACK_ON_LIGHT, image_offset: 134, multibyte_image_offset: 0, space_width: 6, letter_spacing: 0, line_height: 14, tint: COLOR_MASK_NONE, hint: "main-menu buttons: the NORMAL bitmap block; non-EN languages get an 18px TTF" }
    ]

    sg3_glyphs: [
        { code: 0x00, glyph: 1, hint: "control U+0000" }
        { code: 0x01, glyph: 1, hint: "control U+0001" }
        { code: 0x02, glyph: 1, hint: "control U+0002" }
        { code: 0x03, glyph: 1, hint: "control U+0003" }
        { code: 0x04, glyph: 1, hint: "control U+0004" }
        { code: 0x05, glyph: 1, hint: "control U+0005" }
        { code: 0x06, glyph: 1, hint: "control U+0006" }
        { code: 0x07, glyph: 1, hint: "control U+0007" }
        { code: 0x08, glyph: 1, hint: "control U+0008" }
        { code: 0x09, glyph: 1, hint: "control U+0009" }
        { code: 0x0A, glyph: 1, hint: "control U+000A" }
        { code: 0x0B, glyph: 1, hint: "control U+000B" }
        { code: 0x0C, glyph: 1, hint: "control U+000C" }
        { code: 0x0D, glyph: 1, hint: "control U+000D" }
        { code: 0x0F, glyph: 1, hint: "control U+000F" }
        { code: 0x10, glyph: 1, hint: "control U+0010" }
        { code: 0x11, glyph: 1, hint: "control U+0011" }
        { code: 0x21, glyph: 63, hint: "!" }
        { code: 0x22, glyph: 64, hint: "\"" }
        { code: 0x25, glyph: 65, hint: "%" }
        { code: 0x27, glyph: 74, hint: "'" }
        { code: 0x28, glyph: 67, hint: "(" }
        { code: 0x29, glyph: 68, hint: ")" }
        { code: 0x2A, glyph: 66, hint: "*" }
        { code: 0x2B, glyph: 70, hint: "+" }
        { code: 0x2C, glyph: 78, hint: "," }
        { code: 0x2D, glyph: 69, hint: "-" }
        { code: 0x2E, glyph: 79, hint: "." }
        { code: 0x2F, glyph: 77, hint: "/" }
        { code: 0x30, glyph: 62, hint: "0" }
        { code: 0x31, glyph: 53, hint: "1" }
        { code: 0x32, glyph: 54, hint: "2" }
        { code: 0x33, glyph: 55, hint: "3" }
        { code: 0x34, glyph: 56, hint: "4" }
        { code: 0x35, glyph: 57, hint: "5" }
        { code: 0x36, glyph: 58, hint: "6" }
        { code: 0x37, glyph: 59, hint: "7" }
        { code: 0x38, glyph: 60, hint: "8" }
        { code: 0x39, glyph: 61, hint: "9" }
        { code: 0x3A, glyph: 72, hint: ":" }
        { code: 0x3B, glyph: 73, hint: ";" }
        { code: 0x3D, glyph: 71, hint: "=" }
        { code: 0x3F, glyph: 75, hint: "?" }
        { code: 0x41, glyph: 27, hint: "A" }
        { code: 0x42, glyph: 28, hint: "B" }
        { code: 0x43, glyph: 29, hint: "C" }
        { code: 0x44, glyph: 30, hint: "D" }
        { code: 0x45, glyph: 31, hint: "E" }
        { code: 0x46, glyph: 32, hint: "F" }
        { code: 0x47, glyph: 33, hint: "G" }
        { code: 0x48, glyph: 34, hint: "H" }
        { code: 0x49, glyph: 35, hint: "I" }
        { code: 0x4A, glyph: 36, hint: "J" }
        { code: 0x4B, glyph: 37, hint: "K" }
        { code: 0x4C, glyph: 38, hint: "L" }
        { code: 0x4D, glyph: 39, hint: "M" }
        { code: 0x4E, glyph: 40, hint: "N" }
        { code: 0x4F, glyph: 41, hint: "O" }
        { code: 0x50, glyph: 42, hint: "P" }
        { code: 0x51, glyph: 43, hint: "Q" }
        { code: 0x52, glyph: 44, hint: "R" }
        { code: 0x53, glyph: 45, hint: "S" }
        { code: 0x54, glyph: 46, hint: "T" }
        { code: 0x55, glyph: 47, hint: "U" }
        { code: 0x56, glyph: 48, hint: "V" }
        { code: 0x57, glyph: 49, hint: "W" }
        { code: 0x58, glyph: 50, hint: "X" }
        { code: 0x59, glyph: 51, hint: "Y" }
        { code: 0x5A, glyph: 52, hint: "Z" }
        { code: 0x5F, glyph: 80, hint: "_" }
        { code: 0x61, glyph: 1, hint: "a" }
        { code: 0x62, glyph: 2, hint: "b" }
        { code: 0x63, glyph: 3, hint: "c" }
        { code: 0x64, glyph: 4, hint: "d" }
        { code: 0x65, glyph: 5, hint: "e" }
        { code: 0x66, glyph: 6, hint: "f" }
        { code: 0x67, glyph: 7, hint: "g" }
        { code: 0x68, glyph: 8, hint: "h" }
        { code: 0x69, glyph: 9, hint: "i" }
        { code: 0x6A, glyph: 10, hint: "j" }
        { code: 0x6B, glyph: 11, hint: "k" }
        { code: 0x6C, glyph: 12, hint: "l" }
        { code: 0x6D, glyph: 13, hint: "m" }
        { code: 0x6E, glyph: 14, hint: "n" }
        { code: 0x6F, glyph: 15, hint: "o" }
        { code: 0x70, glyph: 16, hint: "p" }
        { code: 0x71, glyph: 17, hint: "q" }
        { code: 0x72, glyph: 18, hint: "r" }
        { code: 0x73, glyph: 19, hint: "s" }
        { code: 0x74, glyph: 20, hint: "t" }
        { code: 0x75, glyph: 21, hint: "u" }
        { code: 0x76, glyph: 22, hint: "v" }
        { code: 0x77, glyph: 23, hint: "w" }
        { code: 0x78, glyph: 24, hint: "x" }
        { code: 0x79, glyph: 25, hint: "y" }
        { code: 0x7A, glyph: 26, hint: "z" }
        { code: 0x88, glyph: 129, hint: "U+0088" }
        { code: 0x8C, glyph: 110, hint: "U+008C" }
        { code: 0x9C, glyph: 111, hint: "U+009C" }
        { code: 0xA1, glyph: 127, hint: "¡" }
        { code: 0xB0, glyph: 130, hint: "°" }
        { code: 0xBF, glyph: 128, hint: "¿" }
        { code: 0xC0, glyph: 114, hint: "À" }
        { code: 0xC1, glyph: 112, hint: "Á" }
        { code: 0xC2, glyph: 113, hint: "Â" }
        { code: 0xC3, glyph: 113, hint: "Ã" }
        { code: 0xC4, glyph: 105, hint: "Ä" }
        { code: 0xC5, glyph: 131, hint: "Å" }
        { code: 0xC6, glyph: 109, hint: "Æ" }
        { code: 0xC7, glyph: 101, hint: "Ç" }
        { code: 0xC8, glyph: 116, hint: "È" }
        { code: 0xC9, glyph: 106, hint: "É" }
        { code: 0xCA, glyph: 115, hint: "Ê" }
        { code: 0xCB, glyph: 115, hint: "Ë" }
        { code: 0xCC, glyph: 119, hint: "Ì" }
        { code: 0xCD, glyph: 117, hint: "Í" }
        { code: 0xCE, glyph: 118, hint: "Î" }
        { code: 0xCF, glyph: 118, hint: "Ï" }
        { code: 0xD1, glyph: 108, hint: "Ñ" }
        { code: 0xD2, glyph: 122, hint: "Ò" }
        { code: 0xD3, glyph: 120, hint: "Ó" }
        { code: 0xD4, glyph: 121, hint: "Ô" }
        { code: 0xD5, glyph: 121, hint: "Õ" }
        { code: 0xD6, glyph: 123, hint: "Ö" }
        { code: 0xD8, glyph: 132, hint: "Ø" }
        { code: 0xD9, glyph: 126, hint: "Ù" }
        { code: 0xDA, glyph: 124, hint: "Ú" }
        { code: 0xDB, glyph: 125, hint: "Û" }
        { code: 0xDC, glyph: 107, hint: "Ü" }
        { code: 0xDD, glyph: 51, hint: "Ý" }
        { code: 0xDF, glyph: 104, hint: "ß" }
        { code: 0xE0, glyph: 83, hint: "à" }
        { code: 0xE1, glyph: 82, hint: "á" }
        { code: 0xE2, glyph: 84, hint: "â" }
        { code: 0xE3, glyph: 81, hint: "ã" }
        { code: 0xE4, glyph: 81, hint: "ä" }
        { code: 0xE5, glyph: 133, hint: "å" }
        { code: 0xE6, glyph: 103, hint: "æ" }
        { code: 0xE7, glyph: 101, hint: "ç" }
        { code: 0xE8, glyph: 87, hint: "è" }
        { code: 0xE9, glyph: 86, hint: "é" }
        { code: 0xEA, glyph: 88, hint: "ê" }
        { code: 0xEB, glyph: 85, hint: "ë" }
        { code: 0xEC, glyph: 91, hint: "ì" }
        { code: 0xED, glyph: 90, hint: "í" }
        { code: 0xEE, glyph: 92, hint: "î" }
        { code: 0xEF, glyph: 89, hint: "ï" }
        { code: 0xF1, glyph: 102, hint: "ñ" }
        { code: 0xF2, glyph: 95, hint: "ò" }
        { code: 0xF3, glyph: 94, hint: "ó" }
        { code: 0xF4, glyph: 96, hint: "ô" }
        { code: 0xF5, glyph: 96, hint: "õ" }
        { code: 0xF6, glyph: 93, hint: "ö" }
        { code: 0xF8, glyph: 134, hint: "ø" }
        { code: 0xF9, glyph: 99, hint: "ù" }
        { code: 0xFA, glyph: 98, hint: "ú" }
        { code: 0xFB, glyph: 100, hint: "û" }
        { code: 0xFC, glyph: 97, hint: "ü" }
        { code: 0xFD, glyph: 25, hint: "ý" }
        { code: 0xFF, glyph: 25, hint: "ÿ" }
    ]
}
