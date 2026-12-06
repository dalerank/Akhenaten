#pragma once

#include "core/encoding.h"
#include "core/tokenum.h"
#include "core/xstring.h"
#include "font_common.h"
#include "core/vfs/dir.h"

#include <stdint.h>
#include <unordered_map>
#include <array>
#include <set>
#include <string>

using e_font_tokens_t = token_holder<e_font, FONT_SMALL_PLAIN, FONT_TYPES_MAX>;
extern const e_font_tokens_t e_font_tokens;

using fonts_vec = std::array<e_font, 2>;

struct font_glyph {
    uint32_t code; // code point
    int imagid;    // texture
    vec2i bearing;
};

using multibyte_map_t = std::unordered_map<uint32_t, font_glyph>;
using font_mbsybols_t = std::array<multibyte_map_t, FONT_TYPES_MAX>;

struct image_packer;
struct imagepak_handle;
class imagepak;
struct game_language;

enum class e_font_mode : uint8_t { sg3_bitmap, ttf, internal_glcd };

struct font_definition {
    e_font font;
    int image_offset;
    int multibyte_image_offset;
    int space_width;
    int letter_spacing;
    int line_height;

    /**
     * Returns the height offset for the specified character
     * @param c Character
     * @param image_height Height of the letter image
     * @param line_height Line height for the font
     * @return Offset to subtract from y coordinate
     */
    int (*image_y_offset)(const uint8_t* c, int image_height, int line_height);

    // Style colour from the localization font_config. Only consulted when the active pack
    // shares one white glyph atlas between styles (see font_config::raster_of).
    uint32_t color = 0xffffffffu;
};

bool fill_font_packer_internal_only(image_packer& font_packer, imagepak_handle font_pack,
  const font_configs_t& font_configs, const font_utf8_symbols_t& utf8_symbols, vfs::path symbols_font, int& cp_index);

bool fill_font_packer_android(image_packer& font_packer, imagepak_handle font_pack, const font_configs_t& font_configs,
  const font_utf8_symbols_t& utf8_symbols, vfs::path symbols_font, int& cp_index);

bool fill_font_packer_pc(image_packer& font_packer, imagepak_handle font_pack, const font_configs_t& font_configs,
  const font_utf8_symbols_t& utf8_symbols, vfs::path symbols_font, int& cp_index);

class fonts_t {
public:
    fonts_t();

    bool internal_only = false;
    xstring custom_font;

    void init();

    const font_definition* definition(e_font font) const;

    /**
     * Gets the letter ID for the specified character and font
     * @param def Font definition
     * @param str Character string
     * @param num_bytes Out: number of bytes consumed by letter
     * @return Letter ID to feed into image_letter(), or -1 if c is no letter
     */
    font_glyph letter_id(const font_definition* def, const uint8_t* str, int* num_bytes);
    bool has_letter(const font_definition* def, const uint8_t* str) const;

    /**
     * Checks whether the font has a glyph for the passed character
     * @param character Character to check
     * @return Boolean true if this character can be drawn on the screen, false otherwise
     */
    bool can_display(const uint8_t* character);

    // True while glyphs sit on the TTF baseline (non-English, English with --font, or no Pharaoh_Fonts.sg3).
    bool ttf_layout() const { return _ttf_layout; }

    // True when styles alias one shared glyph atlas and are tinted at draw time.
    bool use_shared_rasters() const { return _shared_rasters; }

    uint32_t base_color(e_font font) const;

    void regenerate();
    void refresh();
    void enable_sg3_fallback();
    void add_missing_glyph(uint32_t codepoint);
    bool dirty() const { return _dirty; }
    void language_changed();

private:
    font_definition* definition_ref(e_font font);
    void set_letter_id(e_font font, uint32_t character, int imgid, vec2i bearing);
    std::string atlas_key(const game_language& lang) const;
    void select_mode(const game_language& lang);
    int raster_styles(const font_configs_t& font_configs) const;
    void apply_font_configs(const font_configs_t& font_configs);
    font_utf8_symbols_t symbol_set(const game_language& lang) const;
    void clear_atlas(imagepak_handle& font_pack);
    bool rasterize_glyphs(image_packer& font_packer, imagepak_handle& font_pack, const game_language& lang,
      const font_utf8_symbols_t& symbols);
    void place_glyphs(image_packer& font_packer, imagepak_handle& font_pack, vec2i max_texture_sizes);
    void alias_shared_rasters(const font_configs_t& font_configs);

    const int* _font_mapping = nullptr;
    std::array<font_definition, FONT_TYPES_MAX> _font_definitions;
    font_mbsybols_t _mbsymbols;
    std::set<uint32_t> _missing_glyphs;
    e_font_mode _mode = e_font_mode::sg3_bitmap;
    bool _ttf_layout = false;
    bool _dirty = false;
    // True when the active localization reuses glyph atlases across styles
    // (font_config::raster_of). Glyphs are then baked white and tinted per style.
    bool _shared_rasters = false;
    std::string _atlas_key;
    const imagepak* _atlas_pak = nullptr;
    uint32_t _atlas_entries = 0;
};

fonts_t& fonts();
