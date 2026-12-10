#include "input/mouse.h"
#include "core/xvalue.h"
#include "game/game_events.h"
#include "game/sound_effect.h"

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

void mouse::set_position(vec2i p) {
    const vec2i move = p - pos();
    left.track(move);
    middle.track(move);
    right.track(move);
    x = p.x;
    y = p.y;
    is_touch = false;
    is_inside_window = true;
}

void mouse::set_left_down(bool down, int clicks) {
    left.press(down, pos());
    if (!down && clicks >= 2) {
        left.system_change |= mouse_button::SYSTEM_DOUBLE_CLICK;
    }
    is_touch = false;
    is_inside_window = true;
}

void mouse::set_middle_down(bool down) {
    middle.press(down, pos());
    is_touch = false;
    is_inside_window = true;
}

void mouse::set_right_down(bool down) {
    right.press(down, pos());
    is_touch = false;
    is_inside_window = true;
}

void mouse::set_inside_window(bool inside) {
    is_inside_window = inside;
    is_touch = false;
}

void mouse::init() {
    set_inside_window(true);
    touch_input().clear_all();
}

void mouse::determine_button_state() {
    left.update();
    middle.update();
    right.update();
}

void mouse::add_scroll(int step) {
    scrolled += step;
    is_touch = false;
    is_inside_window = true;
}

void mouse::consume() {
    left.went_up = false;
    middle.went_up = false;
    right.went_up = false;
    scrolled = SCROLL_NONE;
}

void mouse::reset_button_state() {
    left.clear();
    middle.clear();
    right.clear();
}

