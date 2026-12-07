#include "keyboard.h"
#include "core/xvalue.h"

#include "core/encoding.h"
#include "core/string.h"
#include "graphics/text.h"
#include "input/keys.h"

#include "platform/platform.h"

#include <algorithm>

keyboard_t& keyboard() {
    return xvalue<keyboard_t>::ref();
}

namespace {

    int utf8_char_bytes(const uint8_t* str) {
        return encoding_get_utf8_character_bytes((char)str[0]);
    }

} // namespace

int keyboard_t::get_current_char_bytes() const {
    return std::min(utf8_char_bytes(&text[cursor_position]), length - cursor_position);
}

void keyboard_t::set_viewport_to_start() {
    viewport_start = 0;
    viewport_end = text_get_max_length_for_width(text, length, font, box_width, 0);
}

void keyboard_t::set_viewport_to_end() {
    viewport_end = length;
    int maxlen = text_get_max_length_for_width(text, length, font, box_width, 1);
    viewport_start = length - maxlen;
}

pcstr keyboard_t::key_modifier_name(int modifier) {
    switch (modifier) {
    case KEY_MOD_CTRL:
        return "Ctrl";
    case KEY_MOD_SHIFT:
        return "Shift";
    case KEY_MOD_GUI:
        return platform.is_macos() ? "Cmd" : "Gui";
    case KEY_MOD_ALT:
        return "Alt";
    default:
        return "";
    }
}

e_key_mode keyboard_t::modifiers() {
    return (e_key_mode)platform.key_modifiers();
}

void keyboard_t::include_cursor_in_viewport() {
    // first check if we can keep the viewport
    const int new_start = viewport_start;
    const int fit = new_start < length
                      ? text_get_max_length_for_width(text + new_start, length - new_start, font, box_width, 0)
                      : 0;
    if (cursor_position >= new_start && cursor_position < new_start + fit) {
        if (new_start + fit >= length) {
            set_viewport_to_end();
        }
        return;
    }
    if (cursor_position <= viewport_cursor_position) {
        // move toward start
        int maxlen
          = text_get_max_length_for_width(text + cursor_position, length - cursor_position, font, box_width, 0);
        if (cursor_position + maxlen < length) {
            viewport_start = cursor_position;
            viewport_end = cursor_position + maxlen;
        } else {
            // all remaining text fits: set to end
            set_viewport_to_end();
        }
    } else {
        // move toward end
        int viewport_length = cursor_position + get_current_char_bytes();
        int maxlen = text_get_max_length_for_width(text, viewport_length, font, box_width, 1);
        if (maxlen < viewport_length) {
            viewport_start = viewport_length - maxlen;
            viewport_end = viewport_length;
        } else {
            // all remaining text fits: set to start
            set_viewport_to_start();
        }
    }
}

void keyboard_t::update_viewport(bool has_changed) {
    if (multiline) {
        viewport_start = 0;
        viewport_end = length;
        viewport_cursor_position = cursor_position;
        return;
    }
    const bool is_within_viewport = cursor_position >= viewport_start && cursor_position < viewport_end;
    if (!has_changed && is_within_viewport) {
        // no update necessary
    } else if (cursor_position == 0)
        set_viewport_to_start();
    else if (cursor_position == length)
        set_viewport_to_end();
    else
        include_cursor_in_viewport();

    viewport_cursor_position = cursor_position;
}

void keyboard_t::start_capture(uint8_t* text, int max_length, bool allow_punctuation, int box_width, e_font font,
  bool multiline) {
    capture = true;
    this->text = text;
    length = string_length(this->text);
    cursor_position = length;
    this->max_length = max_length;
    this->allow_punctuation = allow_punctuation;
    accepted = false;
    this->box_width = box_width;
    this->font = font;
    this->multiline = multiline;
    list_scroll_lines = 0;
    list_scroll_pages = 0;
    update_viewport(true);
    update_text_input();
}

void keyboard_t::refresh() {
    length = string_length(text);
    cursor_position = length;
    update_viewport(true);
}

void keyboard_t::set_input_rect(int x, int y, int width, int height) {
    platform.set_text_input_rect(x, y, width, height);
}

void keyboard_t::set_overlay_text_input(bool active) {
    overlay_text_input = active;
    update_text_input();
}

void keyboard_t::update_text_input() {
    platform.set_text_input(capture || capture_numeric || overlay_text_input);
}

void keyboard_t::show_virtual(const uint8_t *text, int max_length) {
    platform.show_virtual_keyboard(text, max_length);
}

void keyboard_t::hide_virtual() {
    platform.hide_virtual_keyboard();
}

void keyboard_t::resume_capture() {
    capture = true;
    update_text_input();
}

void keyboard_t::pause_capture() {
    capture = false;
    update_text_input();
    hide_virtual();
}

void keyboard_t::stop_capture() {
    capture = false;
    text = nullptr;
    cursor_position = 0;
    length = 0;
    max_length = 0;
    accepted = false;
    multiline = false;
    list_scroll_lines = 0;
    list_scroll_pages = 0;
    update_text_input();
    hide_virtual();
}

void keyboard_t::start_capture_numeric(numeric_callback callback) {
    capture_numeric = true;
    capture_numeric_callback = callback;
    update_text_input();
}

void keyboard_t::stop_capture_numeric() {
    capture_numeric = false;
    capture_numeric_callback = nullptr;
    update_text_input();
}

bool keyboard_t::input_is_accepted() {
    const bool was_accepted = accepted;
    accepted = false;
    return was_accepted;
}

void keyboard_t::shift_right(int start, int end) {
    text[end + 1] = 0;
    while (end > start) {
        end--;
        text[end + 1] = text[end];
    }
}

void keyboard_t::insert_char(const uint8_t* value, int bytes) {
    if (length + bytes >= max_length) {
        return;
    }

    for (int i = 0; i < bytes; i++) {
        shift_right(cursor_position, length);
        text[cursor_position] = value[i];
        cursor_position++;
    }
    length += bytes;
}

void keyboard_t::shift_left(int start, int end) {
    while (start < end) {
        text[start] = text[start + 1];
        start++;
    }
    text[start] = 0;
}

void keyboard_t::remove_current_char() {
    int bytes = get_current_char_bytes();
    for (int i = 0; i < bytes; i++) {
        shift_left(cursor_position, length);
    }
    length -= bytes;
}

void keyboard_t::add_char(const uint8_t* value, int bytes) {
    const int replaced = (!insert && cursor_position < length) ? get_current_char_bytes() : 0;
    if (length - replaced + bytes >= max_length) {
        return;
    }
    if (replaced) {
        remove_current_char();
    }

    insert_char(value, bytes);
}

void keyboard_t::press_return() {
    if (capture && multiline) {
        const uint8_t nl = '\n';
        add_char(&nl, 1);
        update_viewport(true);
    } else {
        accepted = true;
    }
}

void keyboard_t::move_cursor_left() {
    cursor_position--;
    while (cursor_position > 0 && (text[cursor_position] & 0xC0) == 0x80) {
        cursor_position--;
    }
}

void keyboard_t::move_cursor_right() {
    cursor_position += get_current_char_bytes();
}

void keyboard_t::press_backspace() {
    if (capture && cursor_position > 0) {
        move_cursor_left();
        remove_current_char();
        update_viewport(true);
    }
}

void keyboard_t::press_delete() {
    if (capture && cursor_position < length) {
        remove_current_char();
        update_viewport(true);
    }
}

void keyboard_t::press_insert() {
    insert = !insert;
}

void keyboard_t::press_left() {
    if (capture && cursor_position > 0) {
        move_cursor_left();
        update_viewport(false);
    }
}

void keyboard_t::press_right() {
    if (capture && cursor_position < length) {
        move_cursor_right();
        update_viewport(false);
    }
}

void keyboard_t::press_home() {
    if (capture) {
        cursor_position = 0;
        update_viewport(false);
    }
}

void keyboard_t::press_end() {
    if (capture) {
        cursor_position = length;
        update_viewport(false);
    }
}

void keyboard_t::press_list_scroll(int lines, int pages) {
    if (capture) {
        list_scroll_lines += lines;
        list_scroll_pages += pages;
    }
}

int keyboard_t::take_list_scroll(int page_lines) {
    const int lines = list_scroll_lines + list_scroll_pages * page_lines;
    list_scroll_lines = 0;
    list_scroll_pages = 0;
    return lines;
}

void keyboard_t::press_character(const uint8_t* value, int bytes) {
    const uint8_t c = value[0];

    bool add = false;
    if (c == '\n' && multiline)
        add = true;
    else if (c == ' ' || c == '-')
        add = true;
    else if (c >= '0' && c <= '9')
        add = true;
    else if (c >= 'a' && c <= 'z')
        add = true;
    else if (c >= 'A' && c <= 'Z')
        add = true;
    else if (c == ',' || c == '.' || c == '?' || c == '!')
        add = allow_punctuation;
    else if (c >= 0x80)
        add = fonts().can_display(value);

    if (add) {
        add_char(value, bytes);
        update_viewport(true);
    }
}

void keyboard_t::set_text(pcstr text_utf8) {
    if (capture_numeric) {
        char c = text_utf8[0];
        if (c >= '0' && c <= '9')
            capture_numeric_callback(c - '0');

        return;
    }
    if (!capture)
        return;

    const uint8_t* str = (const uint8_t*)text_utf8;
    while (*str) {
        const int bytes = utf8_char_bytes(str);
        int available = 1;
        while (available < bytes && str[available]) {
            available++;
        }
        if (available == bytes) {
            press_character(str, bytes);
        }
        str += available;
    }
}
