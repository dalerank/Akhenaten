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


static void input_number(int number);
static void input_accept(void);
static void close(void);

struct numeric_input_t : public vec2i {
    int max_digits;
    int max_value;
    void (*callback)(int);

    int num_digits;
    int value;
};

numeric_input_t g_numeric_input;

static void init(int x, int y, int max_digits, int max_value, void (*callback)(int)) {
    auto &data = g_numeric_input;
    data.x = x;
    data.y = y;
    data.max_digits = max_digits;
    data.max_value = max_value;
    data.callback = callback;
    data.num_digits = 0;
    data.value = 0;
    keyboard().start_capture_numeric();
}

static void close(void) {
    keyboard().stop_capture_numeric();
    window_go_back();
}

static void draw_number_button(int x, int y, int number) {
    const ui::button_state b = ui::invisible_button({x, y}, {25, 25});
    color color = b.hovered ? COLOR_FONT_BLUE : COLOR_BLACK;
    ui::draw::rect(vec2i{x, y}, vec2i{25, 25}, color);
    const char number_string[2] = {char('0' + number), 0};
    ui::text_centered_abs(number_string, {x, y}, 25, FONT_NORMAL_BLUE, color);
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

static void draw_foreground(int) {
    auto &data = g_numeric_input;
    ui::panel_abs({data.x, data.y}, {8, 14});

    ui::fill_rect(vec2i{data.x + 16, data.y + 16}, vec2i{96, 30}, COLOR_BLACK);
    if (data.num_digits > 0)
        ui::number_centered_abs(data.value, '@', " ", {data.x + 16, data.y + 19}, 92, FONT_NORMAL_BLUE, COLOR_FONT_RED);

    draw_number_button(data.x + 21, data.y + 51, 1);
    draw_number_button(data.x + 51, data.y + 51, 2);
    draw_number_button(data.x + 81, data.y + 51, 3);
    draw_number_button(data.x + 21, data.y + 81, 4);
    draw_number_button(data.x + 51, data.y + 81, 5);
    draw_number_button(data.x + 81, data.y + 81, 6);
    draw_number_button(data.x + 21, data.y + 111, 7);
    draw_number_button(data.x + 51, data.y + 111, 8);
    draw_number_button(data.x + 81, data.y + 111, 9);
    draw_number_button(data.x + 21, data.y + 141, 0);

    if (draw_text_button({data.x + 51, data.y + 141}, {55, 25}, ui::str(44, 16))) {
        input_accept();
    }
    if (draw_text_button({data.x + 21, data.y + 171}, {85, 25}, ui::str(44, 17))) {
        close();
    }
}

static void handle_input() {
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

static void input_number(int number) {
    auto &data = g_numeric_input;
    if (data.num_digits < data.max_digits) {
        data.value = data.value * 10 + number;
        data.num_digits++;
        sound_manager().play_effect(SOUND_EFFECT_BUILD);
    }
}

static void input_accept() {
    auto &data = g_numeric_input;

    close();
    if (data.value > data.max_value)
        data.value = data.max_value;

    data.callback(data.value);
}

void window_numeric_input_show(int x, int y, int max_digits, int max_value, void (*callback)(int)) {
    window_type window = {
      "window_numeric_input",
      [] (int) {},
      draw_foreground,
      handle_input,
    };
    init(x, y, max_digits, max_value, callback);
    window_show(&window);
}
