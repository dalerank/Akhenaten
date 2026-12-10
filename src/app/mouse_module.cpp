#include "app/app.h"
#include "graphics/elements/ui_imgui.h"
#include "input/mouse.h"
#include "input/scroll.h"
#include "input/input.h"
#include "core/frame_hooks.h"
#include "game/game_events.h"
#include "game/sound_effect.h"
#include "game/game_config.h"
#include "platform/arguments.h"

#include <SDL.h>

static void handle_button(const SDL_MouseButtonEvent& event, bool down) {
    auto& m = mouse::ref();
    // Already logical: SDL_RenderSetLogicalSize's event watch maps window pixels.
    // Scaling again shifts the cursor whenever interface scale is not 100%.
    m.set_position({event.x, event.y});
    ui::imgui_io_mouse_pos({event.x, event.y});

    switch (event.button) {
    case SDL_BUTTON_LEFT:
        m.set_left_down(down, event.clicks);
        ui::imgui_io_mouse_button(0, down);
        break;
    case SDL_BUTTON_MIDDLE:
        m.set_middle_down(down);
        ui::imgui_io_mouse_button(2, down);
        break;
    case SDL_BUTTON_RIGHT:
        m.set_right_down(down);
        ui::imgui_io_mouse_button(1, down);
        break;
    }
}

static bool g_window_focused = true;

static void handle_window(const SDL_WindowEvent& event) {
    switch (event.event) {
    case SDL_WINDOWEVENT_ENTER:
        mouse::ref().set_inside_window(true);
        break;
    case SDL_WINDOWEVENT_LEAVE:
        if (g_window_focused && game_features::gameopt_fullscreen.to_bool()) {
            break;
        }
        mouse::ref().set_inside_window(false);
        ui::imgui_io_mouse_leave();
        scroll_state().stop();
        break;
    case SDL_WINDOWEVENT_FOCUS_GAINED:
        g_window_focused = true;
        scroll_state().set_window_focus(true);
        ui::imgui_io_focus(true);
        break;
    case SDL_WINDOWEVENT_FOCUS_LOST:
        g_window_focused = false;
        scroll_state().set_window_focus(false);
        ui::imgui_io_focus(false);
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
            ui::imgui_io_mouse_pos({ev.motion.x, ev.motion.y});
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
            ui::imgui_io_mouse_wheel(ev.wheel.y > 0 ? 1.0f : -1.0f);
        }
        break;
    case SDL_WINDOWEVENT:
        handle_window(ev.window);
        break;
    }
}

static void play_click_sound() {
    if (input::pressed(input::mouse_button::left) && !input::is_touch()) {
        events::emit(event_sound_effect{SOUND_EFFECT_ICON});
    }
}

void ANK_REGISTER_APPLICATION_MODULE(register_mouse_module) {
    g_app.register_mouse_event_handler([](void* ev) { handle_mouse_event(*(const SDL_Event*)ev); });
    frame_events().on_ui_frame_begin.add([] { play_click_sound(); });
}
