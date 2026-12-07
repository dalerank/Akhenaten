#include "window/console.h"
#include "app/game.h"
#include "widget/debug_console.h"
#include "game/game_events.h"
#include "input/mouse.h"
#include "input/hotkey.h"
#include "input/keyboard.h"
#include "input/keys.h"
#include "app/app.h"
#include "platform/platform.h"

#include <SDL.h>

struct keyboard_module_t {
    void handle_key_down(SDL_Event* ev);
    void handle_key_up(SDL_Event* ev);
    void handle_text(SDL_Event* ev);
};

static bool is_typing_key(e_key key, e_key_mode mod) {
    if (!keyboard().is_capturing() || key == KEY_ESCAPE) {
        return false;
    }
    if (mod & (KEY_MOD_CTRL | KEY_MOD_ALT | KEY_MOD_GUI)) {
        return false;
    }
    const bool produces_text = (key >= KEY_A && key <= KEY_EQUALS) || (key >= KEY_SPACE && key <= KEY_SLASH)
                               || (key >= KEY_KP_1 && key <= KEY_KP_DIVIDE) || key == KEY_NON_US;
    if (produces_text) {
        return true;
    }
    if (!keyboard().is_capturing_text()) {
        return false;
    }
    switch (key) {
    case KEY_ENTER:
    case KEY_BACKSPACE:
    case KEY_DELETE:
    case KEY_INSERT:
    case KEY_LEFT:
    case KEY_RIGHT:
    case KEY_HOME:
    case KEY_END:
    case KEY_UP:
    case KEY_DOWN:
    case KEY_PAGEUP:
    case KEY_PAGEDOWN:
        return true;
    default:
        return false;
    }
}

void keyboard_module_t::handle_key_down(SDL_Event* ev) {
    if (SDL_KEYDOWN != ev->type) {
        return;
    }

    SDL_KeyboardEvent* event = &ev->key;
    // handle keyboard input keys
    switch (event->keysym.sym) {
    case SDLK_RETURN:
    case SDLK_KP_ENTER:
        // only send enter if no modifier is also down
        if ((event->keysym.mod & (KMOD_CTRL | KMOD_ALT | KMOD_GUI)) == 0)
            keyboard().press_return();

        break;
    case SDLK_BACKSPACE:
        keyboard().press_backspace();
        break;
    case SDLK_DELETE:
        keyboard().press_delete();
        break;
    case SDLK_INSERT:
        keyboard().press_insert();
        break;
    case SDLK_LEFT:
        keyboard().press_left();
        break;
    case SDLK_RIGHT:
        keyboard().press_right();
        break;
    case SDLK_UP:
    case SDLK_DOWN:
    case SDLK_PAGEUP:
    case SDLK_PAGEDOWN:
        if ((event->keysym.mod & (KMOD_CTRL | KMOD_ALT | KMOD_GUI)) == 0) {
            const int dir = (event->keysym.sym == SDLK_UP || event->keysym.sym == SDLK_PAGEUP) ? -1 : 1;
            const bool page = event->keysym.sym == SDLK_PAGEUP || event->keysym.sym == SDLK_PAGEDOWN;
            keyboard().press_list_scroll(page ? 0 : dir, page ? dir : 0);
        }
        break;
    case SDLK_HOME:
        keyboard().press_home();
        break;
    case SDLK_END:
        keyboard().press_end();
        break;
    case SDLK_AC_BACK:
    case SDLK_ESCAPE:
        if constexpr (platform.is_android()) {
            // Hack: since Android handles the right mouse button as a back button
            // (or even as an "ESC" keypress) and SDL doesn't yet have a proper implementation
            // for this, we'll treat the back button as a right mouse button when the mouse is active
            if (!mouse::get().is_touch) {
                mouse::ref().set_right_down(1);
                return;
            }
            event->keysym.scancode = SDL_SCANCODE_ESCAPE;
        } else if (event->keysym.sym == SDLK_AC_BACK) {
            event->keysym.scancode = SDL_SCANCODE_ESCAPE;
        }
        break;
    }

    // handle hotkeys
    if (debug_windows().console) {
        return;
    }
    e_key key = keyboard_t::get_key_from_scancode(event->keysym.scancode);
    e_key_mode mod = keyboard_t::modifiers_from_sdl(event->keysym.mod);

    if (is_typing_key(key, mod)) {
        return;
    }

    events::emit(event_hotkey_key{key, mod, 1, event->repeat});
}

void keyboard_module_t::handle_key_up(SDL_Event* ev) {
    if (SDL_KEYUP != ev->type) {
        return;
    }

    SDL_KeyboardEvent* event = &ev->key;
    // Right mouse button hack: read above for explanation
    if (platform.is_android() && (event->keysym.sym == SDLK_ESCAPE || event->keysym.sym == SDLK_AC_BACK)
        && !mouse::get().is_touch) {
        mouse::ref().set_right_down(0);
        return;
    }

    if (debug_windows().console) {
        return;
    }

    e_key key = keyboard_t::get_key_from_scancode(event->keysym.scancode);
    int mod = keyboard_t::modifiers_from_sdl(event->keysym.mod);
    events::emit(event_hotkey_key{key, mod, 0, 0});
}

void keyboard_module_t::handle_text(SDL_Event* event) {
    if (SDL_TEXTINPUT != event->type) {
        return;
    }

    SDL_TextInputEvent* text_event = &event->text;
    keyboard().set_text(text_event->text);
}

void ANK_REGISTER_APPLICATION_MODULE(register_keyboard_module) {
    static keyboard_module_t kb;
    g_app.register_keyboard_event_handler([&](void* ev) { kb.handle_key_down((SDL_Event*)ev); });
    g_app.register_keyboard_event_handler([&](void* ev) { kb.handle_key_up((SDL_Event*)ev); });
    g_app.register_keyboard_event_handler([&](void* ev) { kb.handle_text((SDL_Event*)ev); });
}
