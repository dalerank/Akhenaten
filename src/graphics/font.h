#pragma once

#include "core/custom_span.hpp"
#include "core/encoding.h"
#include "core/tokenum.h"
#include "core/xstring.h"
#include "config/font_config.h"
#include "core/vec2i.h"
#include "core/vfs/dir.h"
#include "graphics/image.h"

#include <stdint.h>
#include <unordered_map>
#include <array>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <vector>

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
struct image_packer_rect;
struct imagepak_slot;
struct font_glyph_bitmap;
class imagepak;
struct game_language;
class font_rasterizer;

enum class e_font_mode : uint8_t { sg3_bitmap, ttf, internal_glcd };

struct font_definition {
    e_font font;
    int image_offset;
    int multibyte_image_offset;
    int space_width;
    int letter_spacing;
    int line_height;

    // Style colour from the localization font_config. Only consulted when the active pack
    // shares one white glyph atlas between styles (see font_config::raster_of).
    uint32_t color = 0xffffffffu;

    uint32_t tint = 0;
    uint32_t shadow_color = 0;
    vec2i shadow_offset;
    int shadow_passes = 0;
    int y_offset = 0;
    int outline = 0;
    uint32_t outline_color = 0;
    int glyph_pad = 0;
};

struct font_letter_style {
    uint32_t tint = 0;
    uint32_t shadow_color = 0;
    vec2i shadow_offset;
    int bitmap_shadow_passes = 0;
    int ttf_shadow_passes = 0;
};

struct font_tables_t {
    std::array<int, 256> sg3_glyphs{};
    std::map<uint32_t, int> sg3_lookalikes;
    std::array<font_definition, FONT_TYPES_MAX> definitions{};
    std::array<font_letter_style, FONT_TYPES_MAX> letter_styles{};
    bool empty = true;

    int sg3_glyph(uint32_t code) const;
};

class fonts_t {
public:
    fonts_t();
    ~fonts_t();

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

    /**
     * Checks whether the font has a glyph for the passed character
     * @param character Character to check
     * @return Boolean true if this character can be drawn on the screen, false otherwise
     */
    bool can_display(const uint8_t* character);

    /**
     * Returns the height offset for the specified character
     * @param line_height Line height for the font
     * @return Offset to subtract from y coordinate
     */
    int image_y_offset(int line_height) const;

    // True while glyphs sit on the TTF baseline (non-English, English with --font, or no Pharaoh_Fonts.sg3).
    bool ttf_layout() const { return _ttf_layout; }

    // True when styles alias one shared glyph atlas and are tinted at draw time.
    bool use_shared_rasters() const { return _shared_rasters; }

    void clear_tables();
    void add_font(const font_definition& definition, const xstring& hint);
    void add_font_shadow(e_font font, uint32_t color, vec2i offset, int bitmap_passes, int ttf_passes);
    void add_glyph(uint32_t code, int glyph, const xstring& hint);
    void apply_tables();
    void regenerate();
    void refresh();
    void update();
    void enable_sg3_fallback();
    void add_missing_glyph(uint32_t codepoint);
    void language_changed();

private:
    font_definition* definition_ref(e_font font);
    void set_letter_id(e_font font, uint32_t character, int imgid, vec2i bearing);
    void reset_raster_of();
    const multibyte_map_t& glyphs(e_font font) const { return _mbsymbols[_raster_of[font]]; }
    std::string atlas_key(const game_language& lang) const;
    void select_mode(const game_language& lang);
    int raster_styles(const font_configs_t& font_configs) const;
    void apply_font_configs(const font_configs_t& font_configs);
    void resolve_letter_styles();
    font_utf8_symbols_t symbol_set(const game_language& lang) const;
    void clear_atlas(imagepak_slot& font_pack);
    bool atlas_current(const imagepak_slot& font_pack, const game_language& lang) const;
    static std::unique_ptr<font_rasterizer> open_font(const vfs::path& font, bool required);
    void make_rasterizer(const game_language& lang);
    void rasterize_glyph(const font_config& cfg, uint32_t codepoint, font_glyph_bitmap& bitmap);
    void rasterize_glyphs(image_packer& font_packer, imagepak_slot& font_pack, const font_configs_t& font_configs,
      span_const<uint32_t> codepoints);
    void place_glyphs(image_packer& font_packer, imagepak_slot& font_pack, vec2i max_texture_sizes, int first_image);
    bool append_pending_glyphs();
    void alias_shared_rasters(const font_configs_t& font_configs);
    static bool same_definitions(const font_definition& a, const font_definition& b);
    static bool same_letter_styles(const font_letter_style& a, const font_letter_style& b);
    static bool same_tables(const font_tables_t& a, const font_tables_t& b);
    static int glyph_id_budget(const imagepak_slot& font_pack);
    static void drop_symbols_over_id_budget(font_utf8_symbols_t& symbols, int raster_styles,
      const imagepak_slot& font_pack);
    static void add_glyph_image(image_packer_rect& rect, imagepak_slot& font_pack, const font_config& cfg,
      uint32_t codepoint, const font_glyph_bitmap& bitmap, int sgx_index);
    static int rasterized_styles(const font_configs_t& font_configs);
    static void upload_atlas(imagepak_slot& font_pack, int first_page, int first_image);

    font_tables_t _loaded_tables;
    font_tables_t _tables;
    std::array<font_definition, FONT_TYPES_MAX> _font_definitions{};
    font_mbsybols_t _mbsymbols;
    std::array<e_font, FONT_TYPES_MAX> _raster_of;
    std::set<uint32_t> _missing_glyphs;
    std::set<uint32_t> _pending_glyphs;
    vfs::path _symbols_font;
    std::unique_ptr<font_rasterizer> _rasterizer;
    std::vector<std::unique_ptr<font_rasterizer>> _fallback_rasterizers;
    e_font_mode _mode = e_font_mode::sg3_bitmap;
    bool _ttf_layout = false;
    bool _dirty = false;
    bool _reload_windows = false;
    // True when the active localization reuses glyph atlases across styles
    // (font_config::raster_of). Glyphs are then baked white and tinted per style.
    bool _shared_rasters = false;
    std::string _atlas_key;
    const imagepak* _atlas_pak = nullptr;
    uint32_t _atlas_entries = 0;
};

fonts_t& fonts();
