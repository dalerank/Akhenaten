#include "app/app.h"
#include "input/mouse.h"
#include "input/scroll.h"
#include "platform/arguments.h"

#include <SDL.h>

static void handle_button(const SDL_MouseButtonEvent& event, bool down) {
    auto& m = mouse::ref();
    // Already logical: SDL_RenderSetLogicalSize's event watch maps window pixels.
    // Scaling again shifts the cursor whenever interface scale is not 100%.
    m.set_position({event.x, event.y});

    switch (event.button) {
    case SDL_BUTTON_LEFT:
        m.set_left_down(down, event.clicks);
        break;
    case SDL_BUTTON_MIDDLE:
        m.set_middle_down(down);
        break;
    case SDL_BUTTON_RIGHT:
        m.set_right_down(down);
        break;
    }
}

static void handle_window(const SDL_WindowEvent& event) {
    switch (event.event) {
    case SDL_WINDOWEVENT_ENTER:
        mouse::ref().set_inside_window(true);
        break;
    case SDL_WINDOWEVENT_LEAVE:
        mouse::ref().set_inside_window(false);
        scroll_state().stop();
        break;
    case SDL_WINDOWEVENT_FOCUS_GAINED:
        scroll_state().set_window_focus(true);
        break;
    case SDL_WINDOWEVENT_FOCUS_LOST:
        scroll_state().set_window_focus(false);
        break;
    }
}

static Uint32 event_window_id(const SDL_Event& ev) {
    switch (ev.type) {
    case SDL_MOUSEMOTION:
        return ev.motion.windowID;
    case SDL_MOUSEBUTTONDOWN:
    case SDL_MOUSEBUTTONUP:
        return ev.button.windowID;
    case SDL_MOUSEWHEEL:
        return ev.wheel.windowID;
    case SDL_WINDOWEVENT:
        return ev.window.windowID;
    }
    return 0;
}

static void handle_mouse_event(const SDL_Event& ev) {
    if (g_args.is_integral_tests() && event_window_id(ev) != 0) {
        return;
    }
    switch (ev.type) {
    case SDL_MOUSEMOTION:
        if (ev.motion.which != SDL_TOUCH_MOUSEID) {
            mouse::ref().set_position({ev.motion.x, ev.motion.y});
        }
        break;
    case SDL_MOUSEBUTTONDOWN:
    case SDL_MOUSEBUTTONUP:
        if (ev.button.which != SDL_TOUCH_MOUSEID) {
            handle_button(ev.button, ev.type == SDL_MOUSEBUTTONDOWN);
        }
        break;
    case SDL_MOUSEWHEEL:
        if (ev.wheel.which != SDL_TOUCH_MOUSEID && ev.wheel.y != 0) {
            mouse::ref().add_scroll(ev.wheel.y > 0 ? SCROLL_UP : SCROLL_DOWN);
        }
        break;
    case SDL_WINDOWEVENT:
        handle_window(ev.window);
        break;
    }
}

void ANK_REGISTER_APPLICATION_MODULE(register_mouse_module) {
    g_app.register_mouse_event_handler([](void* ev) { handle_mouse_event(*(const SDL_Event*)ev); });
}
