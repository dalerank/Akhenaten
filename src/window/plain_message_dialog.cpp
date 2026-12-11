#include "plain_message_dialog.h"

#include "core/string.h"
#include "graphics/font.h"
#include "graphics/elements/panel.h"
#include "graphics/elements/ui.h"
#include "graphics/image_groups.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/hotkey.h"
#include "input/input.h"

static void button_ok();

struct plain_message_dialog_t {
    xstring title;
    xstring message;
    xstring debug_info;
};

plain_message_dialog_t plain_message_dialog;

static int init(pcstr title, pcstr message, pcstr info) {
    if (g_window_manager.window_is("window_plain_message_dialog")) {
        // don't show popup over popup
        return 0;
    }

    plain_message_dialog.debug_info = info;
    plain_message_dialog.title = title;
    plain_message_dialog.message = message;
    return 1;
}

static void draw_background(int) {
    const vec2i base = screen_state().dialog_offset;
    ui::panel_abs(base + vec2i{80, 80}, {30, 12});
    ui::text_centered_abs(plain_message_dialog.title.c_str(), base + vec2i{80, 100}, 480, FONT_LARGE_BLACK_ON_LIGHT);
    ui::draw::text_multiline(plain_message_dialog.message.c_str(), base + vec2i{100, 140}, 450,
      FONT_NORMAL_BLACK_ON_LIGHT, 0);
}

static void draw_foreground(int) {
    const vec2i base = screen_state().dialog_offset + vec2i{80, 80};
    if (ui::sprite_button({GROUP_OK_CANCEL_SCROLL_BUTTONS}, base + vec2i{223, 140}, {39, 26}).clicked) {
        button_ok();
    }
}

static void close(void) {
    window_go_back();
}

static void handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested() || hotkey_state().enter_pressed)
        close();
}

static void button_ok() {
    close();
}

void window_plain_message_dialog_show(pcstr title, pcstr message, pcstr debug_info) {
    if (!init(title, message, debug_info)) {
        return;
    }

    static window_type window = {
        "window_plain_message_dialog",
        draw_background,
        draw_foreground,
        handle_input
    };
    window_show(&window);
}
