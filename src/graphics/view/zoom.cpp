#include "zoom.h"

#include "core/calc.h"
#include "das/das_vm.h"
#include "graphics/elements/menu.h"
#include "game/game_config.h"
#include "input/input.h"
#include "lookup.h"
#include "view.h"
#include <cmath>

static zoom_t g_zoom;
static das_config_table_of<zoom_config_t> camera_zoom_table("camera_zoom");

void ANK_REGISTER_CONFIG_ITERATOR(config_load_camera_zoom) {
    camera_zoom_table.load(camera_zoom_table.name, g_zoom.config);
}

zoom_t& camera_zoom() {
    return g_zoom;
}

static void start_touch(const touch_t * first, const touch_t * last, int scale) {
    auto& data = camera_zoom();

    data.touch.active = true;
    data.input_offset = first->current_point;
    data.touch.start_zoom = scale;
    data.touch.current_zoom = scale;
}

void zoom_t::handle_touch(const touch_t * first, const touch_t * last, int scale) {
    if (!touch.active) {
        start_touch(first, last, scale);
        return;
    }

    int original_distance, current_distance;
    vec2i temp;
    temp.x = first->start_point.x - last->start_point.x;
    temp.y = first->start_point.y - last->start_point.y;
    original_distance = (int)sqrtf(temp.x * temp.x + temp.y * temp.y);
    temp.x = first->current_point.x - last->current_point.x;
    temp.y = first->current_point.y - last->current_point.y;
    current_distance = (int)sqrtf(temp.x * temp.x + temp.y * temp.y);

    if (!original_distance || !current_distance) {
        touch.active = false;
        return;
    }

    int finger_distance_percentage = calc_percentage(current_distance, original_distance);
    touch.current_zoom = calc_percentage(touch.start_zoom, finger_distance_percentage);
}

void zoom_t::end_touch() {
    touch.active = false;
}

void zoom_t::handle_mouse() {
    if (touch.active || input::is_touch()) {
        return;
    }

    // Middle button also pans the camera: only a release without a drag is a click.
    if (input::clicked(input::mouse_button::middle)) {
        target = config.zoom_default;
    }

    const e_scroll scrolled = input::wheel();
    if (scrolled != SCROLL_NONE) {
        // Keep wheel steps on the grid zoom_default + k * zoom_speed (clamped only at the limits), in both
        // stepped and smooth modes. Otherwise a clamp at zoom_min/zoom_max shifts every later step and the
        // wheel can never return to exactly 100%: any other value takes the downscaled draw path, which
        // shows tile seams and edge bleeding.
        const float step = config.zoom_speed;
        const float stepped = target + scrolled * step;
        const float snapped = config.zoom_default + std::round((stepped - config.zoom_default) / step) * step;
        target = std::clamp(snapped, config.zoom_min, config.zoom_max);
    }

    input_offset = input::mouse_pos();
}

bool zoom_t::update_value(vec2i* camera_position) {
    if (!game_features::gameui_zoom) {
        target = config.zoom_default;
    }

    const bool has_touch_input = touch.active;
    const float diff = target - zoom;

    if (!has_touch_input && std::fabs(diff) <= config.zoom_epsilon) {
        delta = 0.0f;
        zoom = target;
        return false;
    }

    auto old_zoom = zoom;
    float change = 0.0f;
    if (!has_touch_input) {
        if (!game_features::gameui_smooth_zoom) {
            // Fixed step zoom: immediately set to target without interpolation
            change = diff;
        } else {
            change = diff * config.zoom_lerp_coeff;
        }
    } else {
        change = (float)(touch.current_zoom - zoom);
    }

    // todo: bind camera to max window size... or find a way to mask the borders
    float new_zoom = std::clamp(zoom + change, config.zoom_min, config.zoom_max);

    if (has_touch_input) {
        target = new_zoom;
    } else if (!game_features::gameui_smooth_zoom) {
        // Fixed step zoom: immediately snap to target
        new_zoom = target;
    } else if (std::fabs(target - new_zoom) <= config.zoom_epsilon) {
        new_zoom = target;
    }

    zoom = new_zoom;
    delta = zoom - old_zoom;

    // re-center camera around the input point
    if (!game_features::gameui_smooth_zoom) {
        vec2i old_offset, new_offset;
        old_offset.x = calc_adjust_with_percentage<int>(input_offset.x, (int)old_zoom);
        old_offset.y = calc_adjust_with_percentage<int>(input_offset.y, (int)old_zoom);

        new_offset.x = calc_adjust_with_percentage<int>(input_offset.x, (int)zoom);
        new_offset.y = calc_adjust_with_percentage<int>(input_offset.y, (int)zoom);

        camera_position->x -= new_offset.x - old_offset.x;
        camera_position->y -= new_offset.y - old_offset.y;

        if (!game_features::gameui_smooth_scrolling && !touch.active) {
            *camera_position = viewport_t::snap_to_tile(*camera_position, {0, 0});
        }
    } else {
        // Use float calculations to avoid precision loss and jitter
        float old_offset_x = old_zoom * input_offset.x / 100.0f;
        float old_offset_y = old_zoom * input_offset.y / 100.0f;
        float new_offset_x = zoom * input_offset.x / 100.0f;
        float new_offset_y = zoom * input_offset.y / 100.0f;

        // Calculate smooth delta and apply to camera
        float delta_x = new_offset_x - old_offset_x;
        float delta_y = new_offset_y - old_offset_y;

        camera_position->x -= (int)std::round(delta_x);
        camera_position->y -= (int)std::round(delta_y);
    }
    return true;
}

float zoom_t::ftarget() { return target; }
float zoom_t::fdelta() { return delta; }

float zoom_t::get_scale() {
    return 1.0f / (camera_zoom().zoom / 100.0f);
}

float zoom_t::get_percentage() {
    return (float)(int)(camera_zoom().zoom + 0.5f);
}

void zoom_t::set_value(float z) {
    if (!game_features::gameui_zoom) {
        z = config.zoom_default;
    }

    z = calc_bound(z, config.zoom_min, config.zoom_max);
    zoom = z;
    target = z;
}

void zoom_t::set_scale(float z) {
    set_value(z);
    camera().refresh_viewport();
}
