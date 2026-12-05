#include "app.h"

#include "core/archive.h"
#include "editor/editor.h"
#include "editor/tool.h"
#include "building/construction/build_planner.h"
#include "building/construction/clear.h"
#include "app/game.h"
#include "game/game_config.h"
#include "game/game_events.h"
#include "game/game_events_history.h"
#include "platform/platform.h"
#include "platform/screen.h"
#include "platform/arguments.h"
#include "platform/renderer.h"
#include "widget/debug_console.h"
#include "graphics/screenshot.h"
#include "graphics/elements/ui.h"
#include "core/log.h"
#include "input/mouse.h"
#include "js/js_events.h"
#include "js/js_register.h"
#include "scenario/scenario.h"
#include "window/popup_dialog.h"

#include <SDL.h>

#include <cstdint>

application_t g_app;

ANK_SCRIPT_EVENT(event_request_exit, value)
ANK_SCRIPT_EVENT(event_app_toggle_fullscreen, value)
ANK_SCRIPT_EVENT(event_display_options_apply_resolution, w, h)

void app_window_resize(const vec2i& wsize) {
    SDL_Event event;
    event.user.type = SDL_USEREVENT;
    event.user.code = USER_EVENT_RESIZE;
    event.user.data1 = (void*)(intptr_t)wsize.x;
    event.user.data2 = (void*)(intptr_t)wsize.y;
    SDL_PushEvent(&event);
}

void app_fullscreen(bool fullscreen) {
    app_post_event(fullscreen ? USER_EVENT_FULLSCREEN : USER_EVENT_WINDOWED);
}

void app_post_event(int code) {
    SDL_Event event;
    event.user.type = SDL_USEREVENT;
    event.user.code = code;
    SDL_PushEvent(&event);
}

void app_handle_close_request() {
    if (!game_features::gameui_prompt_save_on_exit) {
        g_app.quit = true;
        return;
    }

    if (editor_is_active()) {
        if (scenario().is_saved) {
            g_app.quit = true;
            return;
        }

        popup_dialog::show_yesno("#popup_dialog_quit_without_saving", [](bool accepted) {
            if (accepted) {
                g_app.quit = true;
            }
        });
        return;
    }

    events::emit(event_app_close_requested{});
}

void app_terminate(const char* message) noexcept {
    logs::critical("%s", message);
    g_platform_screen.show_error_message_box("CRASHED", message);

    std::terminate();
}

void application_t::setup() {
    game_name = "Akhenaten";
    logs::info("Engine set to %s", game_name.c_str());
}

void application_t::register_modules() {
    for (application::ModuleIterator* m = application::ModuleIterator::tail; m; m = m->next) {
        m->func();
    }
}

void application_t::register_keyboard_event_handler(event_handler_cb cb) {
    keyboard_event_handlers.push_back(cb);
}

void application_t::register_mouse_event_handler(event_handler_cb cb) {
    mouse_event_handlers.push_back(cb);
}

void application_t::register_user_event_handler(event_handler_cb cb) {
    user_event_handlers.push_back(cb);
}

void application_t::register_touch_event_handler(event_handler_cb cb) {
    touch_event_handlers.push_back(cb);
}

void application_t::register_hud_end_handler(event_handler_cb cb) {
    hud_end_handlers.push_back(cb);
}

void application_t::handle_window_event(void* ev) {
    if constexpr (platform.is_switch()) {
        return;
    }
    const SDL_WindowEvent& event = ((SDL_Event*)ev)->window;
    switch (event.event) {
    case SDL_WINDOWEVENT_ENTER:
        mouse::ref().set_inside_window(1);
        break;
    case SDL_WINDOWEVENT_LEAVE:
        mouse::ref().set_inside_window(0);
        break;
    case SDL_WINDOWEVENT_SIZE_CHANGED:
        if (!g_platform_screen.ignore_window_size_changed()) {
            g_platform_screen.resize(event.data1, event.data2, 1);
        }
        break;
    case SDL_WINDOWEVENT_MOVED:
        logs::info("Window move to coordinates x: %d y: %d\n", (int)event.data1, (int)event.data2);
        g_platform_screen.move(event.data1, event.data2);
        break;

    case SDL_WINDOWEVENT_SHOWN:
        logs::info("Window %d shown", (unsigned int)event.windowID);
        active = true;
        break;
    case SDL_WINDOWEVENT_HIDDEN:
        logs::info("Window %d hidden", (unsigned int)event.windowID);
        active = false;
        break;
    }
}

void application_t::handle_keyboard_event(void* event) {
    for (auto& handler : keyboard_event_handlers) {
        handler(event);
    }
}

void application_t::handle_mouse_event(void* event) {
    for (auto& handler : mouse_event_handlers) {
        handler(event);
    }
}

void application_t::handle_user_event(void* event) {
    for (auto& handler : user_event_handlers) {
        handler(event);
    }
}

void application_t::handle_touch_event(void* event) {
    for (auto& handler : touch_event_handlers) {
        handler(event);
    }
}

void application_t::handle_hud_end(hud_end_context_t* context) {
    ui::reset_ui_command_queue();
    for (auto& handler : hud_end_handlers) {
        handler(context);
    }
    ui::flush_commands();
}

void application_t::subscribe_events() {
    events::subscribe_permanent([](event_app_center_screen ev) { app_post_event(USER_EVENT_CENTER_WINDOW); });

    events::subscribe_permanent(
      [](event_app_toggle_fullscreen ev) { app_fullscreen(!g_platform_screen.is_window_fullscreen()); });

    events::subscribe_permanent([](event_app_screenshot ev) { graphics_save_screenshot(SCREENSHOT_DISPLAY); });

    events::subscribe_permanent([](event_app_city_screenshot ev) { graphics_save_screenshot(SCREENSHOT_FULL_CITY); });

    events::subscribe_permanent([](event_request_exit ev) { app_post_event(USER_EVENT_QUIT); });

    events::subscribe_permanent([](event_clear_land_confirm ev) { popup_dialog::show_yesno(ev.loc_id, ev.on_yes); });

    events::subscribe_permanent([](event_build_tool_selected ev) { editor_tool().deactivate(); });

    events::subscribe_permanent([](event_display_options_apply_resolution ev) { app_window_resize({ev.w, ev.h}); });
}

void application_t::handle_sdl_event(void* ev) {
    SDL_Event* sdl_event = static_cast<SDL_Event*>(ev);
    switch (sdl_event->type) {
    case SDL_WINDOWEVENT:
        handle_window_event(&sdl_event->window);
        break;

    case SDL_KEYDOWN:
    case SDL_KEYUP:
    case SDL_TEXTINPUT:
        handle_keyboard_event(sdl_event);
        break;

    case SDL_MOUSEMOTION:
    case SDL_MOUSEBUTTONDOWN:
    case SDL_MOUSEBUTTONUP:
    case SDL_MOUSEWHEEL:
        handle_mouse_event(sdl_event);
        break;

    case SDL_FINGERDOWN:
    case SDL_FINGERMOTION:
    case SDL_FINGERUP:
        handle_touch_event(sdl_event);
        break;

    case SDL_RENDER_TARGETS_RESET:
        platform_renderer_invalidate_target_textures();
        break;

    case SDL_RENDER_DEVICE_RESET:
        platform_renderer_invalidate_all_textures();
        break;

    case SDL_QUIT:
        app_handle_close_request();
        break;

    case SDL_USEREVENT:
        if (sdl_event->user.code == USER_EVENT_QUIT) {
            quit = true;
        } else {
            handle_user_event(sdl_event);
        }
        break;

    default:
        break;
    }
}

void application_t::pump_one_frame() {
    platform.per_frame_callback();

    CoreEvent event;
    while (platform.poll_event(&event)) {
        if (!game_imgui_overlay_handle_event(&event)) {
            handle_sdl_event(&event);
        }
    }

    if (quit) {
        return;
    }

    // Under --integraltests the test driver pumps frames manually and must
    // always advance the game loop. The dummy SDL video driver used in CI
    // fires spurious SDL_WINDOWEVENT_HIDDEN events that flip `active` to false;
    // skipping run_and_draw() there would stop processing simulated input (so
    // clicks never reach the UI) and SDL_WaitEvent() could block the run.
    if (active || g_args.is_integral_tests()) {
        if (run_frame) {
            run_frame();
        }
    } else {
        SDL_WaitEvent(NULL);
    }
}
