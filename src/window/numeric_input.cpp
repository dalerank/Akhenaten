#include "numeric_input.h"

#include "graphics/font.h"
#include "graphics/color.h"
#include "graphics/elements/ui.h"
#include "graphics/elements/ui_imgui.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/hotkey.h"
#include "input/input.h"
#include "input/keyboard.h"
#include "sound/sound.h"


struct window_numeric_input : public window_base, public vec2i {
    window_numeric_input() { id = "window_numeric_input"; }

    int max_digits;
    int max_value;
    void (*callback)(int);

    int num_digits;
    int value;

    void init(int px, int py, int digits, int max, void (*on_accept)(int));
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
    void draw_number_button(int bx, int by, int number);
    void input_number(int number);
    void input_accept();
    void close();
};

static window_numeric_input g_window_numeric_input;

void window_numeric_input::init(int px, int py, int digits, int max, void (*on_accept)(int)) {
    x = px;
    y = py;
    max_digits = digits;
    max_value = max;
    callback = on_accept;
    num_digits = 0;
    value = 0;
    keyboard().start_capture_numeric();
}

void window_numeric_input::close() {
    keyboard().stop_capture_numeric();
    window_go_back();
}

void window_numeric_input::draw_number_button(int bx, int by, int number) {
    const ui::button_state b = ui::invisible_button({bx, by}, {25, 25});
    color color = b.hovered ? COLOR_FONT_BLUE : COLOR_BLACK;
    ui::draw::rect(vec2i{bx, by}, vec2i{25, 25}, color);
    const char number_string[2] = {char('0' + number), 0};
    ui::text_centered_abs(number_string, {bx, by}, 25, FONT_NORMAL_BLUE, color);
    if (b.clicked) {
        input_number(number);
    }
}

static bool draw_text_button(vec2i pos, vec2i size, pcstr text) {
    const ui::button_state b = ui::invisible_button(pos, size);
    const color c = b.hovered ? COLOR_FONT_BLUE : COLOR_BLACK;
    ui::draw::rect(pos, size, c);
    ui::text_centered_abs(text, pos + vec2i{0, 6}, size.x, FONT_SMALL_PLAIN, c);
    return b.clicked;
}

void window_numeric_input::draw_background(int flags) {
    window_draw_underlying_window(flags);
}

void window_numeric_input::draw_foreground(int) {
    ui::panel_abs({x, y}, {8, 14});

    ui::fill_rect(vec2i{x + 16, y + 16}, vec2i{96, 30}, COLOR_BLACK);
    if (num_digits > 0)
        ui::number_centered_abs(value, '@', " ", {x + 16, y + 19}, 92, FONT_NORMAL_BLUE, COLOR_FONT_RED);

    draw_number_button(x + 21, y + 51, 1);
    draw_number_button(x + 51, y + 51, 2);
    draw_number_button(x + 81, y + 51, 3);
    draw_number_button(x + 21, y + 81, 4);
    draw_number_button(x + 51, y + 81, 5);
    draw_number_button(x + 81, y + 81, 6);
    draw_number_button(x + 21, y + 111, 7);
    draw_number_button(x + 51, y + 111, 8);
    draw_number_button(x + 81, y + 111, 9);
    draw_number_button(x + 21, y + 141, 0);

    if (draw_text_button({x + 51, y + 141}, {55, 25}, ui::str(44, 16))) {
        input_accept();
    }
    if (draw_text_button({x + 21, y + 171}, {85, 25}, ui::str(44, 17))) {
        close();
    }
}

void window_numeric_input::handle_input() {
    for (int i = 0; const int c = ui::imgui_input_char(i); ++i) {
        if (c >= '0' && c <= '9') {
            input_number(c - '0');
        }
    }
    if (ui::handle_input())
        return;

    if (input_go_back_requested())
        close();

    if (hotkey_state().enter_pressed)
        input_accept();
}

void window_numeric_input::input_number(int number) {
    if (num_digits < max_digits) {
        value = value * 10 + number;
        num_digits++;
        sound_manager().play_effect(SOUND_EFFECT_BUILD);
    }
}

void window_numeric_input::input_accept() {
    close();
    if (value > max_value)
        value = max_value;

    callback(value);
}

void window_numeric_input_show(int x, int y, int max_digits, int max_value, void (*callback)(int)) {
    g_window_numeric_input.init(x, y, max_digits, max_value, callback);
    g_window_manager.show(g_window_numeric_input.stack_ref());
}
