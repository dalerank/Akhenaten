#include "input/mouse.h"
#include "core/xvalue.h"

#include "graphics/screen.h"
#include "input/touch.h"
#include "platform/platform.h"

#include <cstdlib>

const mouse& mouse::get() {
    return ref();
}
mouse& mouse::ref() {
    return xvalue<mouse>::ref();
}

void mouse_button::clear() {
    is_down = false;
    went_down = false;
    went_up = false;
    double_click = false;
    system_change = SYSTEM_NONE;
    physical_down = false;
}

bool mouse_button::dragged() const {
    return travel > touch_config().not_moving_range;
}

void mouse_button::press(bool down, vec2i pos) {
    system_change |= down ? SYSTEM_DOWN : SYSTEM_UP;
    physical_down = down;
    if (down) {
        press_pos = pos;
        travel = 0;
    }
}

void mouse_button::track(vec2i move) {
    if (physical_down) {
        travel += std::abs(move.x) + std::abs(move.y);
    }
}

void mouse_button::update() {
    went_down = (system_change & SYSTEM_DOWN) == SYSTEM_DOWN;
    went_up = (system_change & SYSTEM_UP) == SYSTEM_UP;
    double_click = (system_change & SYSTEM_DOUBLE_CLICK) == SYSTEM_DOUBLE_CLICK;
    system_change = SYSTEM_NONE;
    is_down = physical_down;
}

void mouse::set_from_touch(touch_input_t& touch) {
    const touch_t* first = touch.earliest();
    const touch_t* last = touch.latest();
    x = first->current_point.x;
    y = first->current_point.y;
    scrolled = touch.get_scroll();
    is_inside_window = !first->has_ended;
    is_touch = 1;

    left.system_change = mouse_button::SYSTEM_NONE;
    right.system_change = mouse_button::SYSTEM_NONE;

    if (touch.is_scroll()) {
        reset_button_state();
        return;
    }

    left.is_down = (!first->has_ended && first->in_use);
    left.went_down = first->has_started;
    left.went_up = first->has_ended;
    left.double_click = touch.was_double_click(*first);

    right.is_down = (!last->has_ended && last->in_use);
    right.went_down = last->has_started;
    right.went_up = last->has_ended;

    middle.clear();
}

void mouse::set_position(vec2i p) {
    const vec2i move = p - pos();
    left.track(move);
    middle.track(move);
    right.track(move);
    x = p.x;
    y = p.y;
    is_touch = 0;
    is_inside_window = 1;
}

void mouse::set_left_down(bool down, int clicks) {
    left.press(down, pos());
    if (!down && clicks >= 2) {
        left.system_change |= mouse_button::SYSTEM_DOUBLE_CLICK;
    }
    is_touch = 0;
    is_inside_window = 1;
}

void mouse::set_middle_down(bool down) {
    middle.press(down, pos());
    is_touch = 0;
    is_inside_window = 1;
}

void mouse::set_right_down(bool down) {
    right.press(down, pos());
    is_touch = 0;
    is_inside_window = 1;
}

void mouse::set_inside_window(bool inside) {
    is_inside_window = inside;
    is_touch = 0;
}

void mouse::init() {
    set_inside_window(true);
    emulated_click = e_emulated_click::none;
    touch_input().clear_all();
}

vec2i mouse::warp_position(vec2i p) {
    platform.screen_warp_mouse(&p.x, &p.y);
    return p;
}

void mouse::move_relative(vec2i delta) {
    set_position(warp_position(pos() + delta));
}

void mouse::begin_frame(touch_input_t& touch) {
    if (!apply_touch(touch)) {
        determine_button_state();
    }
    delta = pos() - prev_pos;
    prev_pos = pos();
}

void mouse::end_frame() {
    scrolled = SCROLL_NONE;
}

void mouse::determine_button_state() {
    left.update();
    middle.update();
    right.update();
}

void mouse::add_scroll(int step) {
    scrolled += step;
    is_touch = 0;
    is_inside_window = 1;
}

void mouse::reset_scroll() {
    scrolled = SCROLL_NONE;
}

void mouse::reset_up_state() {
    left.went_up = false;
    middle.went_up = false;
    right.went_up = false;
}

void mouse::reset_button_state() {
    left.clear();
    middle.clear();
    right.clear();
}

const mouse* mouse::in_dialog() const {
    static mouse dialog;
    dialog.left = left;
    dialog.middle = middle;
    dialog.right = right;
    dialog.scrolled = scrolled;
    dialog.is_inside_window = is_inside_window;
    dialog.is_touch = is_touch;

    dialog.x = x - screen_state().dialog_offset.x;
    dialog.y = y - screen_state().dialog_offset.y;
    return &dialog;
}

bool mouse::release_emulated_click() {
    scrolled = SCROLL_NONE;
    switch (emulated_click) {
    case e_emulated_click::left:
        set_left_down(false);
        break;
    case e_emulated_click::right:
        set_right_down(false);
        break;
    default:
        reset_button_state();
        return false;
    }
    determine_button_state();
    emulated_click = e_emulated_click::none;
    return true;
}

void mouse::touchpad_from_touch(touch_input_t& touch) {
    if (release_emulated_click()) {
        return;
    }

    const int num_fingers = touch.active_count();
    if (!num_fingers) {
        return;
    }

    if (touch.any_went_up()) {
        if (num_fingers == 1 && touch.earliest()->was_click()) {
            set_left_down(true);
            determine_button_state();
            emulated_click = e_emulated_click::left;
        } else if (num_fingers == 2 && (touch.earliest()->was_click() || touch.latest()->was_click())) {
            set_right_down(true);
            determine_button_state();
            emulated_click = e_emulated_click::right;
        }
    } else {
        const touch_t* t = touch.earliest();
        if (!t->has_moved) {
            return;
        }
        move_relative(t->frame_movement);
    }
}

bool mouse::apply_touch(touch_input_t& touch) {
    const touch_t* first = touch.earliest();
    if (!first->in_use) {
        is_touch = 0;
        if (emulated_click != e_emulated_click::none) {
            return release_emulated_click();
        }
        return false;
    }

    switch (touch.get_mode()) {
    case e_touch_mode::touchpad:
        touchpad_from_touch(touch);
        break;
    case e_touch_mode::direct:
        scrolled = SCROLL_NONE;
        reset_button_state();
        set_position(warp_position(first->current_point));
        break;
    default:
        set_from_touch(touch);
        break;
    }
    return true;
}
