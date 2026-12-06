#include "text.h"

#include "core/string.h"
#include "graphics/font.h"
#include "graphics/image.h"
#include "graphics/view/view.h"
#include "graphics/painter.h"
#include "graphics/elements/ui.h"
#include "core/log.h"

#include <algorithm>
#include <cstring>

#define ELLIPSIS_LENGTH 4
#define NUMBER_BUFFER_LENGTH 100

// CJK scripts are written without spaces, so the "one word = run of non-space bytes" rule
// below would treat a whole sentence as a single unbreakable word and let it run past the
// text box. Every ideograph / fullwidth glyph is therefore treated as its own word.
static bool is_cjk_codepoint(uint32_t cp) {
    return (cp >= 0x2E80 && cp <= 0x9FFF)    // CJK radicals, kana, unified ideographs
        || (cp >= 0xAC00 && cp <= 0xD7AF)    // Hangul syllables
        || (cp >= 0xF900 && cp <= 0xFAFF)    // CJK compatibility ideographs
        || (cp >= 0xFE30 && cp <= 0xFE4F)    // CJK compatibility forms
        || (cp >= 0xFF00 && cp <= 0xFF65);   // fullwidth forms
}

static uint32_t decode_utf8_at(const uint8_t* s, int num_bytes) {
    switch (num_bytes) {
    case 1: return s[0];
    case 2: return ((s[0] & 0x1F) << 6) | (s[1] & 0x3F);
    case 3: return ((s[0] & 0x0F) << 12) | ((s[1] & 0x3F) << 6) | (s[2] & 0x3F);
    case 4: return ((s[0] & 0x07) << 18) | ((s[1] & 0x3F) << 12) | ((s[2] & 0x3F) << 6) | (s[3] & 0x3F);
    default: return s[0];
    }
}

static uint8_t tmp_line[1000];  // Increased for UTF-8 text (each cyrillic char = 2 bytes)

struct input_cursor_t {
    int capture;
    int seen;
    int position;
    int cursor_position;
    int width;
    int visible;
    time_millis updated;
    int x_offset;
    int y_offset;
    int text_offset_start;
    int text_offset_end;
};

input_cursor_t input_cursor;

struct text_ellipsis_t {
    const uint8_t string[ELLIPSIS_LENGTH] = {'.', '.', '.', 0};
    int width[FONT_TYPES_MAX] = {};

    void reset() { std::fill_n(width, FONT_TYPES_MAX, 0); }
};

static text_ellipsis_t g_text_ellipsis;

static int get_ellipsis_width(e_font font) {
    if (!g_text_ellipsis.width[font])
        g_text_ellipsis.width[font] = text_get_width(g_text_ellipsis.string, font);

    return g_text_ellipsis.width[font];
}

void text_capture_cursor(int cursor_position, int offset_start, int offset_end) {
    input_cursor.capture = 1;
    input_cursor.seen = 0;
    input_cursor.position = 0;
    input_cursor.width = 0;
    input_cursor.cursor_position = cursor_position;
    input_cursor.text_offset_start = offset_start;
    input_cursor.text_offset_end = offset_end;
}

bool text_cursor_capture_active(void) {
    return input_cursor.capture != 0;
}
void text_cursor_consume_capture(void) {
    input_cursor.capture = 0;
    input_cursor.x_offset = 0;
    input_cursor.y_offset = 0;
}
int text_cursor_x_offset(void) {
    return input_cursor.x_offset;
}
int text_cursor_y_offset(void) {
    return input_cursor.y_offset;
}
int text_cursor_width(void) {
    return input_cursor.width;
}

void text_draw_cursor(int x_offset, int y_offset, int is_insert, vec2i base_screen_pos) {
    (void)x_offset;
    (void)y_offset;
    time_millis curr = time_get_millis();
    time_millis diff = curr - input_cursor.updated;

    if (!input_cursor.visible && diff >= 200) {
        input_cursor.visible = 1;
        input_cursor.updated = curr;
    } else if (input_cursor.visible && diff >= 400) {
        input_cursor.visible = 0;
        input_cursor.updated = curr;
    }

    if (input_cursor.visible) {
        if (is_insert) {
            ui::draw_cursor_insert(base_screen_pos);
        } else {
            ui::draw_cursor_block(base_screen_pos, 0);
        }
    }
}

int get_letter_height(const uint8_t* str, e_font font) {
    const font_definition* def = fonts().definition(font);
    int num_bytes = 1;

    const auto glyph = fonts().letter_id(def, str, &num_bytes);
    if (glyph.imagid < 0) {
        return 0;
    }
    const image_t *letter = image_letter(glyph.imagid);
    return letter ? letter->height : 0;
}

int text_get_width(const uint8_t* str, e_font font) {
    if (!str) {
        return 0;
    }

    const font_definition* def = fonts().definition(font);
    int maxlen = 10000;
    int width = 0;

    while (*str && maxlen > 0) {
        int num_bytes = 1;
        if (*str == ' ')
            width += def->space_width;
        else {
            const auto glyph = fonts().letter_id(def, str, &num_bytes);
            if (glyph.imagid >= 0) {
                const image_t* img = image_letter(glyph.imagid);
                if (img != nullptr) {
                    // Same word-end rule as text_draw(): spacing only between letters of a word.
                    const bool word_ends = str[num_bytes] == ' ' || str[num_bytes] == '_' || str[num_bytes] == '\n' || str[num_bytes] == 0;
                    width += img->width + (word_ends ? 0 : def->letter_spacing);
                }
            }
        }
        str += num_bytes;
        maxlen -= num_bytes;
    }

    return width;
}

int get_letter_width(const uint8_t* str, const font_definition* def, int* num_bytes) {
    *num_bytes = 1;
    if (*str == ' ') {
        return def->space_width;
    }

    const auto glyph = fonts().letter_id(def, str, num_bytes);
    if (glyph.imagid >= 0) {
        const image_t *letter = image_letter(glyph.imagid);
        return letter ? letter->width + def->letter_spacing : 0;
    } else {
        return 0;
    }
}

static int get_word_width(const uint8_t* str, e_font font, int* out_num_chars) {
    const font_definition* def = fonts().definition(font);
    int width = 0;
    int guard = 0;
    int word_char_seen = 0;
    int num_chars = 0;
    int last_letter_spacing = 0;

    while (*str && ++guard < 200) {
        int num_bytes = 1;
        if (*str == ' ' || *str == '\n') {
            if (word_char_seen)
                break;

            width += def->space_width;
            str += 1;
            num_chars += 1;
        } else if (*str == '$') {
            if (word_char_seen)
                break;

            str += 1;
            num_chars += 1;
        } else {
            // Normal character (including UTF-8 multi-byte sequences)
            const auto glyph = fonts().letter_id(def, str, &num_bytes);
            if (glyph.imagid >= 0) {
                const image_t* img = image_letter(glyph.imagid);
                if (img != nullptr) {
                    width += img->width;
                    last_letter_spacing = def->letter_spacing;
                    width += last_letter_spacing;
                }
            }

            const uint32_t cp = decode_utf8_at((const uint8_t*)str, num_bytes);
            word_char_seen = 1;
            str += num_bytes;
            num_chars += num_bytes;

            if (is_cjk_codepoint(cp)) {
                break;
            }
        }
    }

    // Remove letter_spacing after the last character
    if (word_char_seen && last_letter_spacing > 0) {
        width -= last_letter_spacing;
    }

    *out_num_chars = num_chars;
    return width;
}

uint32_t text_get_max_length_for_width(const uint8_t* str, int length, e_font font, unsigned int requested_width, int invert) {
    const font_definition* def = fonts().definition(font);
    if (!length)
        length = string_length(str);

    if (invert) {
        unsigned int maxlen = length;
        unsigned int width = 0;
        int last_letter_spacing = 0;
        const uint8_t* s = str;
        while (maxlen) {
            int num_bytes;
            int letter_width = get_letter_width(s, def, &num_bytes);
            width += letter_width;
            if (*s != ' ') {
                last_letter_spacing = def->letter_spacing;
            } else {
                last_letter_spacing = 0;
            }
            s += num_bytes;
            maxlen -= num_bytes;
        }

        // Remove spacing after last letter
        if (last_letter_spacing > 0) {
            width -= last_letter_spacing;
        }

        maxlen = length;
        while (maxlen && width > requested_width) {
            int num_bytes;
            width -= get_letter_width(str, def, &num_bytes);
            str += num_bytes;
            maxlen -= num_bytes;
        }
        return maxlen;
    } else {
        unsigned int maxlen = length;
        unsigned int width = 0;
        int last_letter_spacing = 0;
        int char_count = 0;

        while (maxlen) {
            int num_bytes;
            int letter_width = get_letter_width(str, def, &num_bytes);

            // Check width without the trailing spacing
            int check_width = width + letter_width;
            if (*str != ' ' && char_count > 0) {
                check_width -= def->letter_spacing;
            }

            if (check_width > requested_width)
                break;

            width += letter_width;
            if (*str != ' ') {
                last_letter_spacing = def->letter_spacing;
            } else {
                last_letter_spacing = 0;
            }

            str += num_bytes;
            maxlen -= num_bytes;
            char_count++;
        }
        return length - maxlen;
    }
}

void text_ellipsize(uint8_t* str, e_font font, int requested_width) {
    uint8_t* orig_str = str;
    const font_definition* def = fonts().definition(font);
    int ellipsis_width = get_ellipsis_width(font);
    int maxlen = 10000;
    int width = 0;
    int length_with_ellipsis = 0;
    int last_letter_spacing = 0;
    int has_chars = 0;

    while (*str && maxlen > 0) {
        int num_bytes = 1;
        if (*str == ' ')
            width += def->space_width;
        else {
            const auto glyph = fonts().letter_id(def, str, &num_bytes);
            if (glyph.imagid >= 0) {
                const image_t *letter = image_letter(glyph.imagid);
                if (letter) {
                    width += letter->width;
                    last_letter_spacing = def->letter_spacing;
                    width += last_letter_spacing;
                    has_chars = 1;
                }
            }
        }
        if (ellipsis_width + width - (has_chars ? last_letter_spacing : 0) <= requested_width)
            length_with_ellipsis += num_bytes;

        if (width - (has_chars ? last_letter_spacing : 0) > requested_width)
            break;

        str += num_bytes;
        maxlen -= num_bytes;
    }

    if (10000 - maxlen < string_length(orig_str)) {
        string_copy(g_text_ellipsis.string, orig_str + length_with_ellipsis, ELLIPSIS_LENGTH);
    }
}

int text_draw(const uint8_t *str, int x, int y, e_font font, color color) {
    painter ctx = make_painter();
    return text_draw(ctx, str, x, y, font, color);
}

int text_draw(painter &ctx, const uint8_t* str, int x, int y, e_font font, color color, float scale) {
    y = y - 3;

    const font_definition* def = fonts().definition(font);
    if (!def) {
        return 0;
    }

    int length = string_length(str);
    if (!length) {
        return 0;
    }

    if (input_cursor.capture) {
        str += input_cursor.text_offset_start;
        length = input_cursor.text_offset_end - input_cursor.text_offset_start;
    }

    int current_x = x;

    while (length > 0) {
        int num_bytes = 1;

        if ((unsigned char)*str >= ' ') {
            auto glyph = fonts().letter_id(def, str, &num_bytes);
            int width = 0;

            // '@' is the Julius invisible number-prefix marker (no glyph in Pharaoh_Fonts).
            // Skip it — do not substitute '?' (that produced Culture?65 / ?123).
            if (glyph.imagid < 0 && *str == '@') {
                str += num_bytes;
                length -= num_bytes;
                continue;
            }

            if (glyph.imagid < 0) {
                glyph = fonts().letter_id(def, (uint8_t*)"?", &num_bytes);
            }

            if (*str == ' ' || *str == '_') {
                width = (def->space_width * scale);
            } else {
                const image_t* img = image_letter(glyph.imagid);
                if (img != nullptr) {
                    int height = fonts().image_y_offset(str, img->height, def->line_height);
                    ctx.img_letter(img, font, glyph.imagid, vec2i{current_x, y - height - glyph.bearing.y}, color,
                      scale);
                    // get_word_width()/get_letter_width() count spacing only between letters of a word.
                    const bool word_ends = str[num_bytes] == ' ' || str[num_bytes] == '_' || str[num_bytes] == '\n' || str[num_bytes] == 0;
                    width = (img->width + (word_ends ? 0 : def->letter_spacing)) * scale;
                }
            }

            if (input_cursor.capture && input_cursor.position == input_cursor.cursor_position) {
                if (!input_cursor.seen) {
                    input_cursor.width = width;
                    input_cursor.x_offset = current_x - x;
                    input_cursor.seen = 1;
                }
            }
            current_x += width;
        }

        str += num_bytes;
        length -= num_bytes;
        input_cursor.position += num_bytes;
    }

    if (input_cursor.capture && !input_cursor.seen) {
        input_cursor.width = 4;
        input_cursor.x_offset = current_x - x;
        input_cursor.seen = 1;
    }

    current_x += def->space_width;
    return current_x - x;
}

void text_draw_centered(const uint8_t* str, int x, int y, int box_width, e_font font, color color) {
    int offset = (box_width - (int)text_get_width(str, font)) / 2;
    if (offset < 0) {
        offset = 0;
    }

    text_draw(str, offset + x, y, font, color);
}

int text_draw_left(pcstr str, int x, int y, e_font font, color color) {
    return text_draw(str, x - (int)text_get_width(str, font), y, font, color);
}

static int number_to_string(uint8_t* str, int value, char prefix, const char* postfix) {
    int offset = 0;
    if (prefix)
        str[offset++] = prefix;

    offset += string_from_int(&str[offset], value, 0);
    while (*postfix) {
        str[offset++] = *postfix;
        postfix++;
    }
    str[offset] = 0;
    return offset;
}

int text_draw_number(int value, char prefix, const char* postfix, int x_offset, int y_offset, e_font font) {
    uint8_t str[NUMBER_BUFFER_LENGTH];
    number_to_string(str, value, prefix, postfix);
    return text_draw(str, x_offset, y_offset, font, 0);
}

int text_draw_number_colored(int value, char prefix, const char* postfix, int x_offset, int y_offset, e_font font, color color) {
    uint8_t str[NUMBER_BUFFER_LENGTH];
    number_to_string(str, value, prefix, postfix);
    return text_draw(str, x_offset, y_offset, font, color);
}

void text_draw_number_centered_colored(int value, int x_offset, int y_offset, int box_width, e_font font, color color) {
    uint8_t str[NUMBER_BUFFER_LENGTH];
    number_to_string(str, value, '@', " ");
    text_draw_centered(str, x_offset, y_offset, box_width, font, color);
}

int text_draw_percentage(int value, int x_offset, int y_offset, e_font font) {
    uint8_t str[NUMBER_BUFFER_LENGTH];
    number_to_string(str, value, '@', "%");
    return text_draw(str, x_offset, y_offset, font, 0);
}

int text_draw_label_and_number(const char* label, int value, const char* postfix, int x_offset, int y_offset, e_font font, color color) {
    uint8_t str[2 * NUMBER_BUFFER_LENGTH];
    uint8_t* pos = label ? string_copy((const uint8_t*)label, str, NUMBER_BUFFER_LENGTH) : str;
    number_to_string(pos, value, '@', postfix);
    return text_draw(str, x_offset, y_offset, font, color);
}

void text_draw_label_and_number_centered(const char* label, int value, const char* postfix, int x_offset, int y_offset, int box_width, e_font font, color color) {
    uint8_t str[2 * NUMBER_BUFFER_LENGTH];
    uint8_t* pos = label ? string_copy((const uint8_t*)label, str, NUMBER_BUFFER_LENGTH) : str;
    number_to_string(pos, value, '@', postfix);
    text_draw_centered(str, x_offset, y_offset, box_width, font, color);
}

static bool multiline_take_next_line(pcstr* io_str, int* io_has_more, pcstr full_start, int box_width, e_font font, int* out_begin_idx,
  int* out_end_idx, int* out_visual_begin_idx, int* io_guard) {
    if (!*io_has_more) {
        return false;
    }
    if (++(*io_guard) >= 100) {
        return false;
    }

    constexpr int line_capacity = (int)sizeof(tmp_line) - 1;

    pcstr line_byte_begin = *io_str;
    pcstr str = *io_str;
    int current_width = 0;
    int line_index = 0;
    int has_more = *io_has_more;
    bool visual_begin_set = false;

    while (has_more) {
        int word_num_chars;
        int word_width = get_word_width((const uint8_t*)str, font, &word_num_chars);

        if (line_index > 0 && current_width + word_width >= box_width) {
            break;
        }

        while (line_index == 0 && *str && (unsigned char)*str <= ' ') {
            str++;
            word_num_chars--;
        }

        if (!visual_begin_set) {
            *out_visual_begin_idx = (int)(str - full_start);
            visual_begin_set = true;
        }

        if (line_index + word_num_chars > line_capacity) {
            if (line_index > 0) {
                break;
            }
            word_num_chars = line_capacity;
            while (word_num_chars > 0 && (((const uint8_t*)str)[word_num_chars] & 0xC0) == 0x80) {
                --word_num_chars;
            }
        }

        for (int i = 0; i < word_num_chars; i++) {
            tmp_line[line_index++] = *str++;
        }

        current_width += word_width;

        if (!*str) {
            has_more = 0;
            break;
        } else if (*str == '\n') {
            str++;
            break;
        }

        if (current_width >= box_width) {
            break;
        }
    }

    tmp_line[line_index] = 0;
    *io_str = str;
    *io_has_more = has_more;
    *out_begin_idx = (int)(line_byte_begin - full_start);
    *out_end_idx = (int)(str - full_start);
    if (!visual_begin_set) {
        *out_visual_begin_idx = *out_begin_idx;
    }
    return true;
}

int text_draw_multiline(xstring strkey, vec2i offset, int box_width, e_font font, uint32_t color) {
    int line_height = fonts().definition(font)->line_height;
    if (line_height < 11)
        line_height = 11;

    pcstr str = strkey.c_str();
    pcstr full_start = str;
    int has_more_characters = 1;
    int guard = 0;
    int y = offset.y;

    while (has_more_characters) {
        int begin_idx;
        int end_idx;
        int visual_begin_idx;
        if (!multiline_take_next_line(
              &str, &has_more_characters, full_start, box_width, font, &begin_idx, &end_idx, &visual_begin_idx, &guard)) {
            break;
        }
        (void)begin_idx;
        (void)end_idx;
        (void)visual_begin_idx;
        text_draw(tmp_line, offset.x, y, font, color);
        y += line_height + 5;
    }

    return y - offset.y;
}

int text_draw_multiline_centered(xstring strkey, vec2i offset, int box_width, e_font font, uint32_t color) {
    int line_height = fonts().definition(font)->line_height;
    if (line_height < 11) {
        line_height = 11;
    }

    pcstr str = strkey.c_str();
    pcstr full_start = str;
    int has_more_characters = 1;
    int guard = 0;
    int y = offset.y;

    while (has_more_characters) {
        int begin_idx;
        int end_idx;
        int visual_begin_idx;
        if (!multiline_take_next_line(
              &str, &has_more_characters, full_start, box_width, font, &begin_idx, &end_idx, &visual_begin_idx, &guard)) {
            break;
        }
        (void)begin_idx;
        (void)end_idx;
        (void)visual_begin_idx;
        text_draw_centered(tmp_line, offset.x, y, box_width, font, color);
        y += line_height + 5;
    }

    return y - offset.y;
}

bool text_multiline_cursor_screen_pos(pcstr utf8_full, int cursor_utf8_byte, vec2i text_offset_screen, int box_width, e_font font,
  vec2i* out_screen) {
    const pcstr full_start = utf8_full;
    const int full_len = (int)strlen(utf8_full);
    if (cursor_utf8_byte < 0) {
        cursor_utf8_byte = 0;
    }
    if (cursor_utf8_byte > full_len) {
        cursor_utf8_byte = full_len;
    }

    int line_height = fonts().definition(font)->line_height;
    if (line_height < 11) {
        line_height = 11;
    }
    const int line_spacing = line_height + 5;
    /** Matches single-line caret vs multiline text origin (see input_box_draw). */
    const int caret_y_adjust = 4;

    vec2i last_end = {text_offset_screen.x, text_offset_screen.y + caret_y_adjust};

    if (full_len == 0) {
        *out_screen = last_end;
        return true;
    }

    pcstr str = utf8_full;
    int has_more_characters = 1;
    int guard = 0;
    int line_idx = 0;

    while (has_more_characters) {
        int begin_idx;
        int end_idx;
        int visual_begin_idx;
        if (!multiline_take_next_line(
              &str, &has_more_characters, full_start, box_width, font, &begin_idx, &end_idx, &visual_begin_idx, &guard)) {
            break;
        }

        const pcstr line_byte_begin = full_start + begin_idx;
        const pcstr visual_begin = full_start + visual_begin_idx;

        last_end.x = text_offset_screen.x + text_get_width(tmp_line, font);
        last_end.y = text_offset_screen.y + line_idx * line_spacing + caret_y_adjust;

        if (cursor_utf8_byte >= begin_idx && cursor_utf8_byte <= end_idx) {
            uint8_t slice[8192];
            int prefix_len;
            pcstr slice_src;
            if (cursor_utf8_byte < visual_begin_idx) {
                prefix_len = cursor_utf8_byte - begin_idx;
                slice_src = line_byte_begin;
            } else {
                prefix_len = cursor_utf8_byte - visual_begin_idx;
                slice_src = visual_begin;
            }
            if (prefix_len < 0) {
                prefix_len = 0;
            }
            if (prefix_len >= (int)sizeof(slice)) {
                prefix_len = (int)sizeof(slice) - 1;
            }
            memcpy(slice, slice_src, prefix_len);
            slice[prefix_len] = 0;
            out_screen->x = text_offset_screen.x + text_get_width(slice, font);
            out_screen->y = text_offset_screen.y + line_idx * line_spacing + caret_y_adjust;
            return true;
        }

        line_idx++;
    }

    *out_screen = last_end;
    return true;
}

int text_measure_multiline(pcstr str, int box_width, e_font font) {
    int has_more_characters = 1;
    int guard = 0;
    int num_lines = 0;
    while (has_more_characters) {
        if (++guard >= 100)
            break;

        int current_width = 0;
        int line_has_content = 0;
        while (has_more_characters) {
            int word_num_chars;
            int word_width = get_word_width((const uint8_t*)str, font, &word_num_chars);

            // If adding this word would exceed box width and we already have content, break to next line
            if (line_has_content && current_width + word_width >= box_width) {
                break;
            }

            str += word_num_chars;
            current_width += word_width;
            line_has_content = 1;

            if (!*str) {
                has_more_characters = 0;
                break;
            } else if (*str == '\n') {
                str++;
                break;
            }

            // Check if we've filled the line
            if (current_width >= box_width) {
                break;
            }
        }
        num_lines += 1;
    }
    return num_lines;
}
