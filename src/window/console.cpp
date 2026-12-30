#include "window/console.h"

#include "city/city_warnings.h"
#include "city/city.h"
#include "game/game_events.h"
#include "core/string.h"
#include "core/log.h"
#include "core/profiler.h"
#include "widget/debug_console.h"
#include "graphics/font.h"
#include "building/construction/build_planner.h"
#include "graphics/elements/lang_text.h"
#include "graphics/elements/panel.h"
#include "graphics/elements/ui.h"
#include "core/image_groups.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"
#include "window/window_city.h"
#include "widget/input_box.h"

#include "core/script_native.h"

struct window_console : window_base {
    window_console() { id = "window_file_dialog"; }

    input_box command_input = {160, 208, 20, 2, FONT_NORMAL_WHITE_ON_DARK};
    bstring64 command = "";

    void init();
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
    void send_command();
    void button_back();
};

static window_console g_window_console;

void window_console::init() {
    input_box_start(&command_input, (uint8_t*)command, command.capacity, 1);
}

void window_console::draw_background(int flags) {
    window_draw_underlying_window(flags);
}

void window_console::draw_foreground(int) {
    const vec2i base = screen_state().dialog_offset;
    ui::panel_abs(base + vec2i{128, 160}, {24, 8});
    ui::text_centered_abs("Console", base + vec2i{128, 172}, 384, FONT_LARGE_BLACK_ON_LIGHT);
    ui::text_abs(ui::str(13, 5), base + vec2i{352, 256}, FONT_NORMAL_BLACK_ON_LIGHT);
    ui::text_abs(ui::str(12, 0), base + vec2i{200, 256}, FONT_NORMAL_BLACK_ON_LIGHT);
    input_box_draw(&command_input);
    ui::register_input_box(&command_input);

    const vec2i buttons = base + vec2i{159, 249};
    if (ui::sprite_button({PACK_GENERAL, 90, 8}, buttons + vec2i{0, 2}, {31, 20}).clicked) {
        button_back();
    }
    if (ui::sprite_button({PACK_GENERAL, 193, 4}, buttons + vec2i{305, 0}, {27, 27}).clicked) {
        send_command();
    }
}

void window_console::handle_input() {
    if (ui::handle_input()) {
        return;
    }

    if (input_box_is_accepted(&command_input)) {
        send_command();
        return;
    }

    if (input_go_back_requested()) {
        button_back();
    }
}

void window_console::button_back() {
    input_box_stop(&command_input);
    window_go_back();
}

void window_console::send_command() {
    xstring command_copy;
    command_copy = (pcstr)command_input.text;
    button_back();
    logs::info("Command received: %s", command_copy.c_str());
    events::emit(event_city_warning{ command_copy });
    run_debug_command(command_copy.c_str());
}

void window_console_show() {
    g_window_console.init();
    window_manager().show(g_window_console.stack_ref());
}

void window_show_cheat_console(bool) {
    city_planner().reset();
    window_city_show();
    window_console_show();
}
ANK_FUNCTION(window_show_cheat_console)