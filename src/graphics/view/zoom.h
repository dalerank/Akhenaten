#pragma once

#include "input/touch.h"
#include "core/config_reflect.h"

struct zoom_config_t {
    float zoom_default = 100.f;
    float zoom_min = 25.f;
    float zoom_max = 250.0f;
    float zoom_epsilon = 0.05f;
    float zoom_lerp_coeff = 0.55f;
    float zoom_speed = 26.0f;
};
ANK_CONFIG_STRUCT(zoom_config_t, zoom_default, zoom_min, zoom_max, zoom_epsilon, zoom_lerp_coeff, zoom_speed)

struct zoom_t {
    zoom_config_t config;
    float zoom = config.zoom_default;
    float target = config.zoom_default;
    float delta;
    vec2i input_offset;

    struct {
        bool active;
        int start_zoom;
        int current_zoom;
    } touch;

    void handle_mouse();
    void handle_touch(const touch_t* first, const touch_t * last, int scale);
    void end_touch();

    bool update_value(vec2i* camera_position);
    float ftarget();
    float fdelta();

    float get_scale();
    float get_percentage();
    void set_value(float z);
    void set_scale(float z);
};

zoom_t& camera_zoom();
