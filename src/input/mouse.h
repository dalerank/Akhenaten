#pragma once

#include "input/touch.h"
#include "core/vec2i.h"

struct mouse_button {
    enum e_system_change { SYSTEM_NONE = 0, SYSTEM_UP = 1, SYSTEM_DOWN = 2, SYSTEM_DOUBLE_CLICK = 4 };

    bool is_down = false;      /**< Mouse button is down */
    bool went_down = false;    /**< Mouse button went down during this cycle */
    bool went_up = false;      /**< Mouse button went up during this cycle */
    bool double_click = false; /**< Mouse double clicked during this cycle */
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
    int scrolled = SCROLL_NONE; /**< Scroll state (up/down/none) */
    mouse_button left;          /**< Left mouse button */
    mouse_button middle;        /**< Middle mouse button */
    mouse_button right;         /**< Right mouse button */
    int is_inside_window = 0;   /**< Whether the mouse is in the window */
    int is_touch = 0;           /**< Whether the mouse is a translated touch event */

    static const mouse &get();
    static mouse &ref();

    void init();
    vec2i pos() const { return *this; }
    vec2i frame_delta() const { return delta; }
    const mouse* in_dialog() const;

    void set_inside_window(bool inside);

    void set_position(vec2i p);
    void set_left_down(bool down, int clicks = 1);
    void set_middle_down(bool down);
    void set_right_down(bool down);
    void add_scroll(int step);
    void reset_up_state();
    void reset_scroll();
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

/**
 * Set cursor to the specified cursor in @link input/cursor.h @endlink
 * @param cursor_id Cursor to set
 */
void mouse_set_cursor(int cursor_id);
