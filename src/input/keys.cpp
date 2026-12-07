#include "keys.h"

#include "core/bstring.h"
#include "game/localization.h"
#include "graphics/font.h"
#include "platform/platform.h"

#include <array>
#include <string_view>

namespace {

    struct key_row {
        e_key key;
        pcstr name;
        pcstr display;
        bool layout_char;
    };

    constexpr key_row key_rows[] = {
      {KEY_NONE, "", nullptr, false},
      {KEY_A, "A", nullptr, true},
      {KEY_B, "B", nullptr, true},
      {KEY_C, "C", nullptr, true},
      {KEY_D, "D", nullptr, true},
      {KEY_E, "E", nullptr, true},
      {KEY_F, "F", nullptr, true},
      {KEY_G, "G", nullptr, true},
      {KEY_H, "H", nullptr, true},
      {KEY_I, "I", nullptr, true},
      {KEY_J, "J", nullptr, true},
      {KEY_K, "K", nullptr, true},
      {KEY_L, "L", nullptr, true},
      {KEY_M, "M", nullptr, true},
      {KEY_N, "N", nullptr, true},
      {KEY_O, "O", nullptr, true},
      {KEY_P, "P", nullptr, true},
      {KEY_Q, "Q", nullptr, true},
      {KEY_R, "R", nullptr, true},
      {KEY_S, "S", nullptr, true},
      {KEY_T, "T", nullptr, true},
      {KEY_U, "U", nullptr, true},
      {KEY_V, "V", nullptr, true},
      {KEY_W, "W", nullptr, true},
      {KEY_X, "X", nullptr, true},
      {KEY_Y, "Y", nullptr, true},
      {KEY_Z, "Z", nullptr, true},
      {KEY_1, "1", nullptr, true},
      {KEY_2, "2", nullptr, true},
      {KEY_3, "3", nullptr, true},
      {KEY_4, "4", nullptr, true},
      {KEY_5, "5", nullptr, true},
      {KEY_6, "6", nullptr, true},
      {KEY_7, "7", nullptr, true},
      {KEY_8, "8", nullptr, true},
      {KEY_9, "9", nullptr, true},
      {KEY_0, "0", nullptr, true},
      {KEY_MINUS, "-", "#TR_KEY_MINUS", true},
      {KEY_EQUALS, "=", "#TR_KEY_EQUALS", true},
      {KEY_ENTER, "Enter", "#TR_KEY_ENTER", false},
      {KEY_ESCAPE, "Esc", "#TR_KEY_ESCAPE", false},
      {KEY_BACKSPACE, "Backspace", "#TR_KEY_BACKSPACE", false},
      {KEY_TAB, "Tab", "#TR_KEY_TAB", false},
      {KEY_SPACE, "Space", "#TR_KEY_SPACE", false},
      {KEY_LEFTBRACKET, "[", "#TR_KEY_LEFT_BRACKET", true},
      {KEY_RIGHTBRACKET, "]", "#TR_KEY_RIGHT_BRACKET", true},
      {KEY_BACKSLASH, "\\", "#TR_KEY_BACKSLASH", true},
      {KEY_SEMICOLON, ";", "#TR_KEY_SEMICOLON", true},
      {KEY_APOSTROPHE, "'", "#TR_KEY_APOSTROPHE", true},
      {KEY_GRAVE, "`", "#TR_KEY_GRAVE", true},
      {KEY_COMMA, ",", "#TR_KEY_COMMA", true},
      {KEY_PERIOD, ".", "#TR_KEY_PERIOD", true},
      {KEY_SLASH, "/", "#TR_KEY_SLASH", true},
      {KEY_F1, "F1", nullptr, false},
      {KEY_F2, "F2", nullptr, false},
      {KEY_F3, "F3", nullptr, false},
      {KEY_F4, "F4", nullptr, false},
      {KEY_F5, "F5", nullptr, false},
      {KEY_F6, "F6", nullptr, false},
      {KEY_F7, "F7", nullptr, false},
      {KEY_F8, "F8", nullptr, false},
      {KEY_F9, "F9", nullptr, false},
      {KEY_F10, "F10", nullptr, false},
      {KEY_F11, "F11", nullptr, false},
      {KEY_F12, "F12", nullptr, false},
      {KEY_INSERT, "Insert", "#TR_KEY_INSERT", false},
      {KEY_DELETE, "Delete", "#TR_KEY_DELETE", false},
      {KEY_HOME, "Home", "#TR_KEY_HOME", false},
      {KEY_END, "End", "#TR_KEY_END", false},
      {KEY_PAGEUP, "PageUp", "#TR_KEY_PAGE_UP", false},
      {KEY_PAGEDOWN, "PageDown", "#TR_KEY_PAGE_DOWN", false},
      {KEY_RIGHT, "Right", "#TR_KEY_RIGHT", false},
      {KEY_LEFT, "Left", "#TR_KEY_LEFT", false},
      {KEY_DOWN, "Down", "#TR_KEY_DOWN", false},
      {KEY_UP, "Up", "#TR_KEY_UP", false},
      {KEY_KP_1, "Kp1", "#TR_KEY_KP_1", false},
      {KEY_KP_2, "Kp2", "#TR_KEY_KP_2", false},
      {KEY_KP_3, "Kp3", "#TR_KEY_KP_3", false},
      {KEY_KP_4, "Kp4", "#TR_KEY_KP_4", false},
      {KEY_KP_5, "Kp5", "#TR_KEY_KP_5", false},
      {KEY_KP_6, "Kp6", "#TR_KEY_KP_6", false},
      {KEY_KP_7, "Kp7", "#TR_KEY_KP_7", false},
      {KEY_KP_8, "Kp8", "#TR_KEY_KP_8", false},
      {KEY_KP_9, "Kp9", "#TR_KEY_KP_9", false},
      {KEY_KP_0, "Kp0", "#TR_KEY_KP_0", false},
      {KEY_KP_PERIOD, "Kp.", "#TR_KEY_KP_PERIOD", false},
      {KEY_KP_PLUS, "Kp+", "#TR_KEY_KP_PLUS", false},
      {KEY_KP_MINUS, "Kp-", "#TR_KEY_KP_MINUS", false},
      {KEY_KP_MULTIPLY, "Kp*", "#TR_KEY_KP_MULTIPLY", false},
      {KEY_KP_DIVIDE, "Kp/", "#TR_KEY_KP_DIVIDE", false},
      {KEY_NON_US, "NonUS", "#TR_KEY_NON_US", true},
    };

    constexpr bool key_rows_follow_enum() {
        for (int i = 0; i < KEY_MAX_ITEMS; ++i) {
            if (key_rows[i].key != i) {
                return false;
            }
        }
        return true;
    }
    static_assert(std::size(key_rows) == KEY_MAX_ITEMS && key_rows_follow_enum());

    struct modifier_row {
        e_key_mode modifier;
        pcstr name;
        pcstr display;
        pcstr display_macos;
    };

    constexpr std::array<modifier_row, 4> modifier_rows = {{
      {KEY_MOD_CTRL, "Ctrl", "#TR_KEY_MOD_CTRL", "#TR_KEY_MOD_CTRL"},
      {KEY_MOD_ALT, "Alt", "#TR_KEY_MOD_ALT", "#TR_KEY_MOD_ALT"},
      {KEY_MOD_GUI, "Gui", "#TR_KEY_MOD_GUI", "#TR_KEY_MOD_CMD"},
      {KEY_MOD_SHIFT, "Shift", "#TR_KEY_MOD_SHIFT", "#TR_KEY_MOD_SHIFT"},
    }};

    e_key_mode parse_modifier(std::string_view name) {
        for (const modifier_row& row : modifier_rows) {
            if (name == row.name)
                return row.modifier;
        }
        return KEY_MOD_NONE;
    }

    e_key parse_key(std::string_view name) {
        for (const key_row& row : key_rows) {
            if (row.key != KEY_NONE && name == row.name)
                return row.key;
        }
        return KEY_NONE;
    }

    void cat_key_display_name(bstring128& out, int key) {
        const key_row& row = key_rows[(key > KEY_NONE && key < KEY_MAX_ITEMS) ? key : KEY_NONE];
        if (row.layout_char) {
            const bstring32 layout_name = platform.key_name(key);
            if (!layout_name.empty() && fonts().can_display((const uint8_t*)layout_name.c_str())) {
                out.cat(layout_name.c_str());
                return;
            }
        }
        out.cat(row.display ? localization().text_from_key(row.display) : row.name);
    }

} // namespace

pcstr key_modifier_display_name(e_key_mode modifier) {
    for (const modifier_row& row : modifier_rows) {
        if (row.modifier == modifier) {
            return localization().text_from_key(platform.is_macos() ? row.display_macos : row.display);
        }
    }
    return "";
}

bstring64 key_combination_name(e_key key, e_key_mode modifiers) {
    bstring64 name;
    for (const modifier_row& row : modifier_rows) {
        if (modifiers & row.modifier) {
            name.cat(row.name, " ");
        }
    }
    name.cat(key_rows[key].name);
    return name;
}

bool key_combination_from_name(pcstr name, e_key& key, e_key_mode& modifiers) {
    key = KEY_NONE;
    modifiers = KEY_MOD_NONE;

    std::string_view rest = name;
    while (!rest.empty()) {
        const size_t space = rest.find(' ');
        const std::string_view token = rest.substr(0, space);
        rest = (space == std::string_view::npos) ? std::string_view{} : rest.substr(space + 1);
        if (token.empty())
            continue;

        e_key_mode mod = parse_modifier(token);
        if (mod != KEY_MOD_NONE) {
            modifiers = (e_key_mode)(modifiers | mod);
        } else {
            key = parse_key(token);
            if (key == KEY_NONE)
                return false;
        }
    }

    return key != KEY_NONE;
}

bstring128 key_combination_display_name(int key, int modifiers) {
    bstring128 result;
    for (const modifier_row& row : modifier_rows) {
        if (modifiers & row.modifier) {
            result.cat(key_modifier_display_name(row.modifier), " ");
        }
    }
    cat_key_display_name(result, key);
    return result;
}
