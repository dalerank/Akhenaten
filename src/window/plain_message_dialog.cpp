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

struct window_plain_message_dialog : window_base {
    window_plain_message_dialog() { id = "window_plain_message_dialog"; }

    xstring title;
    xstring message;
    xstring debug_info;

    int init(pcstr new_title, pcstr new_message, pcstr info);
    void draw_background(int flags) override;
    void draw_foreground(int flags) override;
    void handle_input() override;
    void close();
};

static window_plain_message_dialog g_window_plain_message_dialog;

int window_plain_message_dialog::init(pcstr new_title, pcstr new_message, pcstr info) {
    if (g_window_manager.window_is("window_plain_message_dialog")) {
        // don't show popup over popup
        return 0;
    }

    debug_info = info;
    title = new_title;
    message = new_message;
    return 1;
}

void window_plain_message_dialog::draw_background(int) {
    const vec2i base = screen_state().dialog_offset;
    ui::panel_abs(base + vec2i{80, 80}, {30, 12});
    ui::text_centered_abs(title.c_str(), base + vec2i{80, 100}, 480, FONT_LARGE_BLACK_ON_LIGHT);
    ui::draw::text_multiline(message.c_str(), base + vec2i{100, 140}, 450, FONT_NORMAL_BLACK_ON_LIGHT, 0);
}

void window_plain_message_dialog::draw_foreground(int) {
    const vec2i base = screen_state().dialog_offset + vec2i{80, 80};
    if (ui::sprite_button({GROUP_OK_CANCEL_SCROLL_BUTTONS}, base + vec2i{223, 140}, {39, 26}).clicked) {
        close();
    }
}

void window_plain_message_dialog::close() {
    window_go_back();
}

void window_plain_message_dialog::handle_input() {
    if (ui::handle_input())
        return;
    if (input_go_back_requested() || hotkey_state().enter_pressed)
        close();
}

void window_plain_message_dialog_show(pcstr title, pcstr message, pcstr debug_info) {
    if (!g_window_plain_message_dialog.init(title, message, debug_info)) {
        return;
    }

    g_window_manager.show(g_window_plain_message_dialog.stack_ref());
}
