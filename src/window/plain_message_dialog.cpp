#include "plain_message_dialog.h"

#include "core/string.h"
#include "graphics/font.h"
#include "graphics/elements/image_button.h"
#include "graphics/elements/panel.h"
#include "graphics/elements/ui.h"
#include "graphics/image_groups.h"
#include "graphics/text.h"
#include "graphics/window.h"
#include "input/input.h"

static void button_ok(int param1, int param2);

static image_button buttons[] = {
  {223, 140, 39, 26, IB_NORMAL, GROUP_OK_CANCEL_SCROLL_BUTTONS, 0, button_ok, button_none, 1, 0, 1},
};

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
    ui::push(ui::cmd_t::text_multiline, ui::opt::Pos{base + vec2i{100, 140}}, ui::opt::BoxWidth{450},
      ui::opt::Font{FONT_NORMAL_BLACK_ON_LIGHT}, ui::opt::TextColor{0},
      ui::opt::Caption{plain_message_dialog.message.c_str()});
}

static void draw_foreground(int) {
    image_buttons_push_commands(screen_state().dialog_offset + vec2i{80, 80}, buttons, 1);
}

static void close(void) {
    window_go_back();
}

static void handle_input(const mouse* m, const hotkeys* h) {
    const mouse dialog_mouse = m->in_dialog();
    if (image_buttons_handle_mouse(&dialog_mouse, {80, 80}, buttons, 1, 0))
        return;
    if (input_go_back_requested(m, h) || h->enter_pressed)
        close();
}

static void button_ok(int param1, int param2) {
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
