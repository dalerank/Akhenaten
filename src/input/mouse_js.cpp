#include "input/input.h"

#include "core/app_module.h"
#include "core/frame_hooks.h"
#include "core/xvalue.h"
#include "input/touch.h"
#include "js/js_game.h"

struct js_mouse_button {
    bool is_down = false;
    bool went_down = false;
    bool went_up = false;
    bool double_click = false;

    void refresh(input::mouse_button button) {
        is_down = input::down(button);
        went_down = input::pressed(button);
        went_up = input::released(button) && !input::taken_by_ui(button);
        double_click = input::double_clicked(button);
    }
};

struct js_mouse_t {
    int x = 0;
    int y = 0;
    int scrolled = SCROLL_NONE;
    js_mouse_button left;
    js_mouse_button middle;
    js_mouse_button right;
    bool is_inside_window = false;
    bool is_touch = false;

    void refresh() {
        const vec2i pos = input::mouse_pos();
        x = pos.x;
        y = pos.y;
        scrolled = input::wheel();
        left.refresh(input::mouse_button::left);
        middle.refresh(input::mouse_button::middle);
        right.refresh(input::mouse_button::right);
        is_inside_window = input::mouse_inside();
        is_touch = input::is_touch();
    }

    void consume() {
        left.went_up = false;
        middle.went_up = false;
        right.went_up = false;
        scrolled = SCROLL_NONE;
    }
};

js_mouse_t& js_mouse() {
    return xvalue<js_mouse_t>::ref();
}

void ank_global_obj_bind_field(js_State* J, js_StringNode name, js_mouse_button* ptr) {
    J->newobject();
    ank_global_obj_bind_field(J, js_intern("is_down"), &ptr->is_down);
    ank_global_obj_bind_field(J, js_intern("went_down"), &ptr->went_down);
    ank_global_obj_bind_field(J, js_intern("went_up"), &ptr->went_up);
    ank_global_obj_bind_field(J, js_intern("double_click"), &ptr->double_click);
    js_setproperty(J, -2, name);
}

ANK_GLOBAL_OBJECT(js_mouse(), __mouse, x, y, scrolled, left, middle, right, is_inside_window, is_touch);

void __mouse_reset_up_state() {
    js_mouse().consume();
}
ANK_FUNCTION(__mouse_reset_up_state)

vec2i __touch_earliest_current() {
    return touch_input().earliest()->current_point;
}
ANK_FUNCTION(__touch_earliest_current)

int __touch_earliest_has_started() {
    return touch_input().earliest()->has_started;
}
ANK_FUNCTION(__touch_earliest_has_started)

int __touch_earliest_has_ended() {
    return touch_input().earliest()->has_ended;
}
ANK_FUNCTION(__touch_earliest_has_ended)

int __touch_earliest_was_click() {
    return touch_input().earliest()->was_click();
}
ANK_FUNCTION(__touch_earliest_was_click)

void ANK_REGISTER_APPLICATION_MODULE(register_js_mouse) {
    frame_events().on_ui_frame_begin.add([] { js_mouse().refresh(); });
}
