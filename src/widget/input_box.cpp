#include "input_box.h"

#include "core/string.h"

#include <algorithm>
#include "graphics/elements/ui.h"
#include "input/keyboard.h"
#include "graphics/screen.h"
#include "graphics/text.h"

using namespace ui::opt;

static void set_text_input_rect(const input_box* box) {
    const vec2i base = screen_state().dialog_offset;
    keyboard().set_input_rect(base.x + box->x, base.y + box->y, box->width_blocks * INPUT_BOX_BLOCK_SIZE,
      box->height_blocks * INPUT_BOX_BLOCK_SIZE);
}

void input_box_start(input_box* box, uint8_t* text, int length, int allow_punctuation) {
    box->text = text;
    box->max_length = length;
    box->allow_punctuation = allow_punctuation;
    int text_width = (box->width_blocks - 2) * INPUT_BOX_BLOCK_SIZE;
    keyboard().start_capture(text, length, allow_punctuation, text_width, box->font, box->multiline);
    set_text_input_rect(box);
    keyboard().show_virtual(box->text, box->max_length);
}

void input_box_pause(input_box* box) {
    keyboard().pause_capture();
}

void input_box_resume(input_box* box) {
    keyboard().resume_capture();
    if (box->text) {
        set_text_input_rect(box);
        keyboard().show_virtual(box->text, box->max_length);
    }
}

void input_box_stop(input_box* box) {
    box->text = 0;
    keyboard().stop_capture();
    keyboard().set_input_rect(0, 0, 0, 0);
}

void input_box_refresh_text(input_box* box) {
    if (keyboard().is_capturing_buffer(box->text)) {
        keyboard().refresh();
    }
}

int input_box_is_accepted(input_box* box) {
    return keyboard().input_is_accepted();
}

static int is_mouse_inside_input(const mouse* m, const input_box* box) {
    return m->x >= box->x && m->x < box->x + box->width_blocks * INPUT_BOX_BLOCK_SIZE && m->y >= box->y
           && m->y < box->y + box->height_blocks * INPUT_BOX_BLOCK_SIZE;
}

void input_box_draw(const input_box* box) {
    const vec2i base = screen_state().dialog_offset;
    const int text_x = box->x + 16;
    const int text_y = box->y + 10;
    const vec2i panel_px = {box->width_blocks * INPUT_BOX_BLOCK_SIZE, box->height_blocks * INPUT_BOX_BLOCK_SIZE};

    ui::push(ui::cmd_t::panel_inner, Pos{base + vec2i{box->x, box->y}}, Size{vec2i{box->width_blocks, box->height_blocks}});

    if (box->multiline) {
        const int box_width_px = (box->width_blocks - 2) * INPUT_BOX_BLOCK_SIZE;
        const vec2i text_origin = base + vec2i{text_x, text_y - 3};
        ui::push(ui::cmd_t::clip_set, Pos{base + vec2i{box->x, box->y}}, Size{panel_px});
        ui::push(ui::cmd_t::text_multiline, Pos{text_origin}, BoxWidth{box_width_px}, Font{box->font}, TextColor{0},
          Caption{(pcstr)box->text});
        ui::push(ui::cmd_t::clip_reset);

        const int caret_here = keyboard().is_capturing_buffer(box->text);
        if (caret_here) {
            const int cursor_byte = std::min(keyboard().get_cursor_abs_offset(), string_length(box->text));
            vec2i caret_screen;
            text_multiline_cursor_screen_pos((pcstr)box->text, cursor_byte, text_origin, box_width_px, box->font,
              &caret_screen);
            text_draw_cursor(0, 0, keyboard().is_insert(), caret_screen);
        }
    } else {
        const int caret_here = keyboard().is_capturing_buffer(box->text);
        if (caret_here) {
            ui::cursor_capture(keyboard().get_cursor_position(), keyboard().get_offset_start(),
              keyboard().get_offset_end());
        }
        ui::push(ui::cmd_t::text_colored, Pos{base + vec2i{text_x, text_y - 3}}, Font{box->font}, TextColor{0}, BoxWidth{0},
          Caption{(pcstr)box->text});
        if (caret_here) {
            text_draw_cursor(text_x, text_y + 1, keyboard().is_insert(), base + vec2i{text_x, text_y + 1});
            ui::cursor_consume();
        }
    }
}

int input_box_handle_mouse(const mouse* m, const input_box* box) {
    if (!m->left.went_up)
        return 0;

    int selected = is_mouse_inside_input(m, box);
    if (selected) {
        const int text_width = (box->width_blocks - 2) * INPUT_BOX_BLOCK_SIZE;
        keyboard().stop_capture();
        keyboard().start_capture(box->text, box->max_length, box->allow_punctuation, text_width, box->font,
          box->multiline);
        if (box->host_input) {
            ui::set_active_text_input(box->host_input);
        }
        set_text_input_rect(box);
        keyboard().show_virtual(box->text, box->max_length);
    } else {
        keyboard().hide_virtual();
    }
    return selected;
}
