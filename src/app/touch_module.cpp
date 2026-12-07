#include "app/app.h"
#include "graphics/screen.h"
#include "input/touch.h"
#include "platform/platform.h"

#include <SDL.h>

static vec2i touch_coordinates(const SDL_TouchFingerEvent& event) {
    return {(int)(event.x * screen_width()), (int)(event.y * screen_height())};
}

static void handle_finger_down(const SDL_TouchFingerEvent& event) {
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
    touch_input().finger_down(event.fingerId, touch_coordinates(event), event.timestamp);
}

static void handle_touch_event(const SDL_Event& ev) {
    switch (ev.type) {
    case SDL_FINGERDOWN:
        handle_finger_down(ev.tfinger);
        break;
    case SDL_FINGERMOTION:
        touch_input().finger_move(ev.tfinger.fingerId, touch_coordinates(ev.tfinger), ev.tfinger.timestamp);
        break;
    case SDL_FINGERUP:
        touch_input().finger_up(ev.tfinger.fingerId, ev.tfinger.timestamp);
        break;
    }
}

void ANK_REGISTER_APPLICATION_MODULE(register_touch_module) {
    g_app.register_touch_event_handler([](void* ev) { handle_touch_event(*(const SDL_Event*)ev); });
}
