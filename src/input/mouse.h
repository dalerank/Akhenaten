#pragma once

#include "input/touch.h"
#include "core/vec2i.h"

struct mouse_button {
    enum e_system_change { SYSTEM_NONE = 0, SYSTEM_UP = 1, SYSTEM_DOWN = 2, SYSTEM_DOUBLE_CLICK = 4 };

    bool is_down = false;
    bool went_down = false;
    bool went_up = false;
    bool double_click = false;
    int system_change = SYSTEM_NONE;
    bool physical_down = false;
    vec2i press_pos;
    int travel = 0;

    bool dragged() const;
    bool clicked() const { return went_up && !dragged(); }
    void press(bool down, vec2i pos);
    void track(vec2i move);
    void clear();
    void update();
};

struct mouse : public vec2i {
    int scrolled = SCROLL_NONE;
    mouse_button left;
    mouse_button middle;
    mouse_button right;
    bool is_inside_window = false;
    bool is_touch = false;

    static const mouse &get();
    static mouse &ref();

    void init();
    vec2i pos() const { return *this; }
    vec2i frame_delta() const { return delta; }
    mouse in_dialog() const;

    void set_inside_window(bool inside);

    void set_position(vec2i p);
    void set_left_down(bool down, int clicks = 1);
    void set_middle_down(bool down);
    void set_right_down(bool down);
    void add_scroll(int step);
    void consume();
    void reset_button_state();
    void determine_button_state();
    void begin_frame(touch_input_t& touch);
    void end_frame();

private:
    enum class e_emulated_click { none, left, right };

    bool apply_touch(touch_input_t& touch);
    void set_from_touch(touch_input_t& touch);
    void touchpad_from_touch(touch_input_t& touch);
    bool release_emulated_click();
    vec2i warp_position(vec2i p);
    void move_relative(vec2i delta);

    e_emulated_click emulated_click = e_emulated_click::none;
    vec2i prev_pos;
    vec2i delta;
};

void mouse_set_cursor(int cursor_id);
