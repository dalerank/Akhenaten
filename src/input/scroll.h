#pragma once

#include "core/direction.h"
#include "core/speed.h"
#include "core/vec2i.h"

#include <array>


struct scroll_intent {
    vec2i delta;
    bool tile_step = false;
};

struct scroll_t {
    enum class type {
        city = 0,
        empire = 1,
    };

    enum class drag_source {
        touch = 0,
        mouse = 1,
        middle_mouse_pan = 2,
    };

    enum class arrow_dir {
        up = 0,
        down = 1,
        left = 2,
        right = 3,
    };

    struct config_t {
        int mouse_border = 1;
        int touch_border = 100;
        int drag_min_delta = 4;
        int drag_decay_time = 350;
        int regular_decay_time = 75;
        int key_wait_time_after_hold = 500;
        int ms_per_step = 12;
        int ms_min = 2;
        float mouse_pan_log_k = 0.052f;
        std::array<int, 11> step_city{{60, 44, 30, 20, 16, 12, 10, 8, 6, 4, 2}};
        std::array<int, 11> step_empire{{20, 15, 10, 7, 5, 4, 3, 3, 2, 2, 1}};

        const std::array<int, 11>& steps_for(type t) const { return t == type::city ? step_city : step_empire; }
    } config;

    bool in_progress() const;
    bool is_dragging() const { return drag.active && drag.moved; }
    e_direction take_edge_direction();

    scroll_intent intent(type t);
    bool blocks_sim_ticks();
    void jump();

    void drag_start(drag_source source);
    bool drag_end();

    void stop();

    void set_custom_margins(vec2i pos, vec2i size);
    void restore_margins();

    void arrow(arrow_dir which, bool down);
    void set_edge_input(bool enabled);
    void set_window_focus(bool focused);
    bool window_focus() const { return window_focused; }

private:
    enum class key_state {
        unpressed = 0,
        pressed = 1,
        held = 2,
    };

    struct arrow_key_t {
        key_state state = key_state::unpressed;
        time_millis last_change = 0;

        bool is_active() const { return state != key_state::unpressed; }
    };

    struct arrows_t {
        arrow_key_t up;
        arrow_key_t down;
        arrow_key_t left;
        arrow_key_t right;
    };

    struct drag_t {
        bool active = false;
        bool is_touch = false;
        bool apply_middle_mouse_pan_speed = false;
        bool moved = false;
        vec2i delta;
        vec2i travel;
        time_millis sample_time = 0;
        double frame_ms = SPEED_FRAME_TIME_MS;
    };

    struct camera_speed_t {
        speed_type x{};
        speed_type y{};
        bool decaying = false;
        float modifier_x = 0.f;
        float modifier_y = 0.f;
    };

    struct margins_t {
        bool active = false;
        vec2i pos;
        vec2i size;
    };

    bool edge_input = true;
    bool window_focused = true;
    bool is_scrolling = false;
    bool tile_step = false;
    bool jumped = false;
    e_direction edge_direction = DIR_8_NONE;
    arrows_t arrows;
    drag_t drag;
    camera_speed_t speed;
    time_millis last_time = 0;
    margins_t limits;

    bool is_smooth() const;
    bool should_scroll();
    int speed_factor() const;
    void clear_speed();
    float dampen_mouse_relative_pan_delta(float d) const;
    bool arrow_value(arrow_key_t& arrow);
    void set_arrow(arrow_key_t& arrow, bool down);
    void restart_arrow_unless(arrow_key_t& arrow, const arrow_key_t* exception);
    void restart_arrows_except(const arrow_key_t* arrow);
    bool set_arrow_input(arrow_key_t& arrow, const arrow_key_t* opposite_arrow);
    int get_direction();
    static int direction_from_sides(bool top, bool left, bool bottom, bool right);
    bool set_speed_from_drag(bool keep_delta);
    bool set_speed_from_input(type t);
};

scroll_t& scroll_state();
