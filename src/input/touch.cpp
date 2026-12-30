#include "input/touch.h"
#include "core/config_reflect.h"
#include "core/config_registry.h"
#include "core/xvalue.h"
#include "das/das_vm.h"

#include <cstdlib>

ANK_CONFIG_STRUCT(touch_config_t, click_time, not_moving_range, scroll_finger_radius, move_end_tolerance,
  stale_touch_time)

static touch_config_t g_touch_config;
static das_config_table_of<touch_config_t> touch_config_table("touch_config");

void ANK_REGISTER_CONFIG_ITERATOR(config_load_touch_config) {
    touch_config_table.load(touch_config_table.name, g_touch_config);
}

const touch_config_t& touch_config() {
    return g_touch_config;
}

touch_input_t& touch_input() {
    return xvalue<touch_input_t>::ref();
}

bool touch_t::start_delayed() const {
    return has_started && !has_moved && !has_ended
           && ((time_get_millis() - start_time) < g_touch_config.click_time / 2);
}

bool touch_t::not_click() const {
    return has_moved || (!has_ended && (time_get_millis() - start_time) >= g_touch_config.click_time)
           || (has_ended && (last_change_time - start_time) >= g_touch_config.click_time);
}

bool touch_t::was_click() const {
    return has_ended && !has_moved && (last_change_time - start_time) < g_touch_config.click_time;
}

const touch_t* touch_input_t::earliest() const {
    time_millis timestamp = -1;
    int touch_index = MAX_ACTIVE_TOUCHES;
    for (int i = 0; i < MAX_ACTIVE_TOUCHES; ++i) {
        const touch_t& t = finger[i];
        if (t.in_use && !t.start_delayed() && t.start_time < timestamp) {
            timestamp = t.start_time;
            touch_index = i;
        }
    }
    return &finger[touch_index];
}

const touch_t* touch_input_t::earliest_raw() const {
    time_millis timestamp = -1;
    int touch_index = MAX_ACTIVE_TOUCHES;
    for (int i = 0; i < MAX_ACTIVE_TOUCHES; ++i) {
        const touch_t& t = finger[i];
        if (t.in_use && t.start_time < timestamp) {
            timestamp = t.start_time;
            touch_index = i;
        }
    }
    return &finger[touch_index];
}

const touch_t* touch_input_t::latest() const {
    int active_touches = 0;
    time_millis timestamp = 0;
    int touch_index = MAX_ACTIVE_TOUCHES;
    for (int i = 0; i < MAX_ACTIVE_TOUCHES; ++i) {
        const touch_t& t = finger[i];
        if (t.in_use && !t.start_delayed()) {
            ++active_touches;
            if (t.start_time > timestamp) {
                timestamp = t.start_time;
                touch_index = i;
            }
        }
    }
    return (active_touches > 1) ? &finger[touch_index] : &finger[MAX_ACTIVE_TOUCHES];
}

int touch_input_t::active_count() const {
    int active_touches = 0;
    for (int i = 0; i < MAX_ACTIVE_TOUCHES; ++i) {
        if (finger[i].in_use)
            ++active_touches;
    }
    return active_touches;
}

bool touch_input_t::was_double_click(const touch_t& t) const {
    return t.was_click() && old_touch.was_click() && (t.start_time > old_touch.last_change_time)
           && (t.start_time - old_touch.last_change_time) < g_touch_config.click_time;
}

bool touch_input_t::is_scroll() const {
    if (active_count() != 2)
        return false;

    const touch_t* first = earliest();
    const touch_t* last = latest();
    return ((last->start_time - first->start_time) < g_touch_config.click_time) && !last->was_click();
}

int touch_input_t::get_scroll() {
    const touch_t* first = earliest();
    const touch_t* last = latest();
    if (!is_scroll() || !first->has_moved || !last->has_moved)
        return SCROLL_NONE;

    if (!last_scroll_position)
        last_scroll_position = first->start_point.y;

    int delta_x = abs((first->current_point.x - first->start_point.x) - (last->current_point.x - last->start_point.x));
    int delta_y = abs((first->current_point.y - first->start_point.y) - (last->current_point.y - last->start_point.y));
    if (delta_x > g_touch_config.scroll_finger_radius || delta_y > g_touch_config.scroll_finger_radius)
        return SCROLL_NONE;

    int delta = first->current_point.y - last_scroll_position;
    if (abs(delta) < g_touch_config.not_moving_range * 2)
        return SCROLL_NONE;

    last_scroll_position = first->current_point.y;
    return (delta > 0) ? SCROLL_UP : SCROLL_DOWN;
}

int touch_input_t::unused_index() const {
    int i = 0;
    while (i < MAX_ACTIVE_TOUCHES) {
        if (!finger[i].in_use)
            break;

        ++i;
    }
    return i;
}

int touch_input_t::index_of_finger(int64_t finger_id) const {
    for (int i = 0; i < MAX_ACTIVE_TOUCHES; ++i) {
        if (finger_ids[i] == finger_id && finger[i].in_use)
            return i;
    }
    return MAX_ACTIVE_TOUCHES;
}

void touch_input_t::finger_down(int64_t finger_id, vec2i start_coords, time_millis start_time) {
    int index = unused_index();
    if (index == MAX_ACTIVE_TOUCHES)
        return;

    touch_t& t = finger[index];
    t.in_use = true;
    t.has_started = true;
    t.has_ended = false;
    t.start_point = start_coords;
    t.current_point = start_coords;
    t.previous_frame_point = start_coords;
    t.frame_movement = {0, 0};
    t.last_movement = t.frame_movement;
    t.start_time = start_time;
    t.last_change_time = start_time;
    finger_ids[index] = finger_id;
}

void touch_input_t::finger_move(int64_t finger_id, vec2i current_coords, time_millis current_time) {
    int index = index_of_finger(finger_id);
    if (index == MAX_ACTIVE_TOUCHES)
        return;

    touch_t& t = finger[index];
    t.last_change_time = current_time;
    t.current_point = current_coords;
    if ((abs(current_coords.x - t.start_point.x) > g_touch_config.not_moving_range)
        || (abs(current_coords.y - t.start_point.y) > g_touch_config.not_moving_range))
        t.has_moved = true;
}

void touch_input_t::finger_up(int64_t finger_id, time_millis current_time) {
    int index = index_of_finger(finger_id);
    if (index == MAX_ACTIVE_TOUCHES)
        return;

    touch_t& t = finger[index];
    t.has_ended = true;
    // This is needed because sometimes SDL waits for up to three frames to register the touch end
    if (current_time - t.last_change_time < g_touch_config.move_end_tolerance)
        t.frame_movement = t.last_movement;

    finger_ids[index] = 0;
}

void touch_input_t::clear_all() {
    finger.fill({});
    finger_ids.fill(0);
    old_touch = {};
    last_scroll_position = 0;
}

void touch_input_t::reset(bool reset_old_touch) {
    time_millis now = time_get_millis();
    for (int i = 0; i < MAX_ACTIVE_TOUCHES; ++i) {
        touch_t& t = finger[i];
        if (!t.in_use)
            continue;

        if (!t.has_ended && (now - t.last_change_time > g_touch_config.stale_touch_time)) {
            t.has_ended = true;
        }

        if (t.has_ended) {
            t.in_use = false;
            if (!reset_old_touch)
                old_touch = t;
            else {
                old_touch.last_change_time = 0;
            }
            t.has_started = false;
            t.has_moved = false;
            t.has_ended = false;
            last_scroll_position = 0;
        } else {
            t.frame_movement = t.current_point - t.previous_frame_point;
            if (t.frame_movement.x != 0 || t.frame_movement.y != 0)
                t.last_movement = t.frame_movement;

            t.previous_frame_point = t.current_point;
            t.has_started = t.start_delayed();
        }
    }
}

bool touch_input_t::any_went_up() const {
    for (int i = 0; i < MAX_ACTIVE_TOUCHES; ++i) {
        if (finger[i].has_ended)
            return true;
    }
    return false;
}

void touch_input_t::cycle_mode() {
    mode = static_cast<e_touch_mode>((static_cast<int>(mode) + 1) % static_cast<int>(e_touch_mode::count));
}
