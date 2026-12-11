#include "keyboard.h"
#include "core/xvalue.h"

#include "core/encoding.h"
#include "graphics/text.h"
#include "input/keys.h"

#include "platform/platform.h"

#include "imgui.h"
#include "imgui_internal.h"

#include <algorithm>

keyboard_t& keyboard() {
    return xvalue<keyboard_t>::ref();
}

namespace {

    int utf8_char_bytes(const uint8_t* str) {
        return encoding_get_utf8_character_bytes((char)str[0]);
    }

} // namespace

void keyboard_t::set_viewport_to_start() {
    viewport_start = 0;
    viewport_end = text_get_max_length_for_width(edit.text(), edit.length(), font, box_width, 0);
}

void keyboard_t::set_viewport_to_end() {
    const int length = edit.length();
    viewport_end = length;
    int maxlen = text_get_max_length_for_width(edit.text(), length, font, box_width, 1);
    viewport_start = length - maxlen;
}

e_key_mode keyboard_t::modifiers() {
    return (e_key_mode)platform.key_modifiers();
}

void keyboard_t::include_cursor_in_viewport() {
    const uint8_t* text = edit.text();
    const int length = edit.length();
    const int cursor_position = edit.cursor();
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
        int viewport_length = cursor_position + edit.char_bytes();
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
    const int cursor_position = edit.cursor();
    if (multiline) {
        viewport_start = 0;
        viewport_end = edit.length();
        viewport_cursor_position = cursor_position;
        return;
    }
    const bool is_within_viewport = cursor_position >= viewport_start && cursor_position < viewport_end;
    if (!has_changed && is_within_viewport) {
        // no update necessary
    } else if (cursor_position == 0)
        set_viewport_to_start();
    else if (cursor_position == edit.length())
        set_viewport_to_end();
    else
        include_cursor_in_viewport();

    viewport_cursor_position = cursor_position;
}

void keyboard_t::start_capture(uint8_t* text, int max_length, bool allow_punctuation, int box_width, e_font font,
  bool multiline) {
    capture = true;
    edit.attach(text, max_length);
    this->allow_punctuation = allow_punctuation;
    accepted = false;
    this->box_width = box_width;
    this->font = font;
    this->multiline = multiline;
    update_viewport(true);
    update_text_input();
}

void keyboard_t::refresh() {
    edit.reload();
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
    edit.detach();
    accepted = false;
    multiline = false;
    update_text_input();
    hide_virtual();
}

void keyboard_t::start_capture_numeric() {
    capture_numeric = true;
    update_text_input();
}

void keyboard_t::stop_capture_numeric() {
    capture_numeric = false;
    update_text_input();
}

bool keyboard_t::input_is_accepted() {
    const bool was_accepted = accepted;
    accepted = false;
    return was_accepted;
}

void keyboard_t::press_return() {
    if (capture && multiline) {
        const uint8_t nl = '\n';
        edit.insert(&nl, 1, !insert);
        update_viewport(true);
    } else {
        accepted = true;
    }
}

void keyboard_t::press_backspace() {
    if (capture && edit.backspace()) {
        update_viewport(true);
    }
}

void keyboard_t::press_delete() {
    if (capture && edit.erase()) {
        update_viewport(true);
    }
}

void keyboard_t::press_insert() {
    insert = !insert;
}

void keyboard_t::press_left() {
    if (capture && edit.move_left()) {
        update_viewport(false);
    }
}

void keyboard_t::press_right() {
    if (capture && edit.move_right()) {
        update_viewport(false);
    }
}

void keyboard_t::press_home() {
    if (capture) {
        edit.move_home();
        update_viewport(false);
    }
}

void keyboard_t::press_end() {
    if (capture) {
        edit.move_end();
        update_viewport(false);
    }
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
        edit.insert(value, bytes, !insert);
        update_viewport(true);
    }
}

void keyboard_t::type_text(pcstr text_utf8) {
    if (!is_editing())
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

void keyboard_t::edit_from_imgui_io() {
    const ImGuiIO& io = ImGui::GetIO();
    for (const ImWchar c : io.InputQueueCharacters) {
        char utf8[5];
        ImTextCharToUtf8(utf8, c);
        type_text(utf8);
    }
    struct edit_key {
        ImGuiKey key;
        void (keyboard_t::*press)();
        bool repeat;
    };
    static const edit_key keys[] = {
      {ImGuiKey_Backspace, &keyboard_t::press_backspace, true},
      {ImGuiKey_Delete, &keyboard_t::press_delete, true},
      {ImGuiKey_Insert, &keyboard_t::press_insert, false},
      {ImGuiKey_LeftArrow, &keyboard_t::press_left, true},
      {ImGuiKey_RightArrow, &keyboard_t::press_right, true},
      {ImGuiKey_Home, &keyboard_t::press_home, true},
      {ImGuiKey_End, &keyboard_t::press_end, true},
    };
    for (const edit_key& k : keys) {
        if (ImGui::IsKeyPressed(k.key, k.repeat)) {
            (this->*k.press)();
        }
    }
    const bool plain = !io.KeyCtrl && !io.KeyAlt && !io.KeySuper;
    if (plain && (ImGui::IsKeyPressed(ImGuiKey_Enter) || ImGui::IsKeyPressed(ImGuiKey_KeypadEnter))) {
        press_return();
    }
}
