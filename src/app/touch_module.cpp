#include "app/app.h"
#include "core/frame_hooks.h"
#include "graphics/elements/ui_imgui.h"
#include "graphics/screen.h"
#include "input/input.h"
#include "input/touch.h"
#include "platform/platform.h"

#include <SDL.h>

struct touch_pointer_t {
    enum class e_emulated_click { none, left, right };

    e_emulated_click emulated_click = e_emulated_click::none;
    bool finger_on_screen = false;

    void frame(touch_input_t& touch);
    void from_touch(touch_input_t& touch);
    void touchpad(touch_input_t& touch);
    bool release_emulated_click();
    void move_pointer(vec2i p);
    static vec2i coordinates(const SDL_TouchFingerEvent& event);
    static void handle_finger_down(const SDL_TouchFingerEvent& event);
    static void handle_event(const SDL_Event& ev);
};

vec2i touch_pointer_t::coordinates(const SDL_TouchFingerEvent& event) {
    return {(int)(event.x * screen_width()), (int)(event.y * screen_height())};
}

void touch_pointer_t::handle_finger_down(const SDL_TouchFingerEvent& event) {
    if constexpr (platform.is_macos() && !platform.is_ios()) {
        // Attempt to disable trackpad touches on MacOS
        static SDL_TouchID trackpad_id;
        if (!trackpad_id)
            trackpad_id = SDL_GetTouchDevice(0);

        if (event.touchId == trackpad_id)
            return;
    }
#if defined(__vita__)
    // Only use main screen for vita
    if (event.touchId == 1)
        return;
#endif
    touch_input().finger_down(event.fingerId, coordinates(event), event.timestamp);
}

void touch_pointer_t::handle_event(const SDL_Event& ev) {
    switch (ev.type) {
    case SDL_FINGERDOWN:
        handle_finger_down(ev.tfinger);
        break;
    case SDL_FINGERMOTION:
        touch_input().finger_move(ev.tfinger.fingerId, coordinates(ev.tfinger), ev.tfinger.timestamp);
        break;
    case SDL_FINGERUP:
        touch_input().finger_up(ev.tfinger.fingerId, ev.tfinger.timestamp);
        break;
    }
}

void touch_pointer_t::move_pointer(vec2i p) {
    platform.screen_warp_mouse(&p.x, &p.y);
    ui::imgui_io_mouse_pos(p);
}

bool touch_pointer_t::release_emulated_click() {
    switch (emulated_click) {
    case e_emulated_click::left:
        ui::imgui_io_mouse_button(0, false);
        break;
    case e_emulated_click::right:
        ui::imgui_io_mouse_button(1, false);
        break;
    default:
        return false;
    }
    emulated_click = e_emulated_click::none;
    return true;
}

void touch_pointer_t::touchpad(touch_input_t& touch) {
    if (release_emulated_click()) {
        return;
    }

    const int num_fingers = touch.active_count();
    if (!num_fingers) {
        return;
    }

    if (touch.any_went_up()) {
        if (num_fingers == 1 && touch.earliest()->was_click()) {
            ui::imgui_io_mouse_button(0, true);
            emulated_click = e_emulated_click::left;
        } else if (num_fingers == 2 && (touch.earliest()->was_click() || touch.latest()->was_click())) {
            ui::imgui_io_mouse_button(1, true);
            emulated_click = e_emulated_click::right;
        }
        return;
    }

    const touch_t* t = touch.earliest();
    if (t->has_moved) {
        move_pointer(input::mouse_pos() + t->frame_movement);
    }
}

void touch_pointer_t::from_touch(touch_input_t& touch) {
    const touch_t* first = touch.earliest();
    const touch_t* last = touch.latest();
    ui::imgui_io_mouse_pos(first->current_point, true);
    finger_on_screen = true;
    const int scrolled = touch.get_scroll();
    if (scrolled) {
        ui::imgui_io_mouse_wheel((float)-scrolled, true);
    }
    if (touch.is_scroll()) {
        return;
    }
    if (first->has_started) {
        ui::imgui_io_mouse_button(0, true, true);
    }
    if (first->has_ended) {
        ui::imgui_io_mouse_button(0, false, true);
    }
    if (last->has_started) {
        ui::imgui_io_mouse_button(1, true, true);
    }
    if (last->has_ended) {
        ui::imgui_io_mouse_button(1, false, true);
    }
}

void touch_pointer_t::frame(touch_input_t& touch) {
    if (!touch.earliest()->in_use) {
        release_emulated_click();
        if (finger_on_screen) {
            ui::imgui_io_mouse_leave(true);
            finger_on_screen = false;
        }
        return;
    }

    switch (touch.get_mode()) {
    case e_touch_mode::touchpad:
        touchpad(touch);
        break;
    case e_touch_mode::direct:
        move_pointer(touch.earliest()->current_point);
        break;
    default:
        from_touch(touch);
        break;
    }
}

void ANK_REGISTER_APPLICATION_MODULE(register_touch_module) {
    static touch_pointer_t pointer;
    g_app.register_touch_event_handler([](void* ev) { touch_pointer_t::handle_event(*(const SDL_Event*)ev); });
    frame_events().on_frame_begin.add([] { pointer.frame(touch_input()); });
}
