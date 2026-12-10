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
#include "core/app_events.h"
#include "core/frame_hooks.h"
#include "editor/editor.h"
#include "graphics/window.h"
#include "input/scroll.h"
#include "window/js_window_registry.h"
#include "city/object_info.h"
#include "figuretype/figure_transport_ship.h"
#include "figuretype/figure_war_ship.h"
#include "window/window_batalion_info.h"
#include "window/window_city_military.h"
#include "window/window_city_mode.h"
#include "window/window_city_transport.h"
#include "window/window_city_warship.h"
#include "window/window_info.h"

#include <SDL.h>
#include "graphics/elements/ui_imgui.h"
#include "imgui.h"

ImGuiKey ImGui_ImplSDL2_KeyEventToImGuiKey(SDL_Keycode keycode, SDL_Scancode scancode);

struct keyboard_module_t {
    void handle_key_down(SDL_Event* ev);
    void handle_key_up(SDL_Event* ev);
    void handle_text(SDL_Event* ev);
    void feed_imgui_key(const SDL_KeyboardEvent& event, bool down);
    void process_hotkeys();
    static ImGuiKey imgui_key(e_key key);
    static e_key_mode key_mods();
};

ImGuiKey keyboard_module_t::imgui_key(e_key key) {
    if (key >= KEY_A && key <= KEY_Z) {
        return (ImGuiKey)(ImGuiKey_A + (key - KEY_A));
    }
    if (key >= KEY_1 && key <= KEY_9) {
        return (ImGuiKey)(ImGuiKey_1 + (key - KEY_1));
    }
    if (key >= KEY_F1 && key <= KEY_F12) {
        return (ImGuiKey)(ImGuiKey_F1 + (key - KEY_F1));
    }
    if (key >= KEY_KP_1 && key <= KEY_KP_9) {
        return (ImGuiKey)(ImGuiKey_Keypad1 + (key - KEY_KP_1));
    }
    struct key_pair {
        e_key key;
        ImGuiKey imgui;
    };
    static const key_pair keys[] = {
      {KEY_0, ImGuiKey_0},
      {KEY_MINUS, ImGuiKey_Minus},
      {KEY_EQUALS, ImGuiKey_Equal},
      {KEY_ENTER, ImGuiKey_Enter},
      {KEY_ESCAPE, ImGuiKey_Escape},
      {KEY_BACKSPACE, ImGuiKey_Backspace},
      {KEY_TAB, ImGuiKey_Tab},
      {KEY_SPACE, ImGuiKey_Space},
      {KEY_LEFTBRACKET, ImGuiKey_LeftBracket},
      {KEY_RIGHTBRACKET, ImGuiKey_RightBracket},
      {KEY_BACKSLASH, ImGuiKey_Backslash},
      {KEY_SEMICOLON, ImGuiKey_Semicolon},
      {KEY_APOSTROPHE, ImGuiKey_Apostrophe},
      {KEY_GRAVE, ImGuiKey_GraveAccent},
      {KEY_COMMA, ImGuiKey_Comma},
      {KEY_PERIOD, ImGuiKey_Period},
      {KEY_SLASH, ImGuiKey_Slash},
      {KEY_INSERT, ImGuiKey_Insert},
      {KEY_DELETE, ImGuiKey_Delete},
      {KEY_HOME, ImGuiKey_Home},
      {KEY_END, ImGuiKey_End},
      {KEY_PAGEUP, ImGuiKey_PageUp},
      {KEY_PAGEDOWN, ImGuiKey_PageDown},
      {KEY_RIGHT, ImGuiKey_RightArrow},
      {KEY_LEFT, ImGuiKey_LeftArrow},
      {KEY_DOWN, ImGuiKey_DownArrow},
      {KEY_UP, ImGuiKey_UpArrow},
      {KEY_KP_0, ImGuiKey_Keypad0},
      {KEY_KP_PERIOD, ImGuiKey_KeypadDecimal},
      {KEY_KP_PLUS, ImGuiKey_KeypadAdd},
      {KEY_KP_MINUS, ImGuiKey_KeypadSubtract},
      {KEY_KP_MULTIPLY, ImGuiKey_KeypadMultiply},
      {KEY_KP_DIVIDE, ImGuiKey_KeypadDivide},
      {KEY_NON_US, ImGuiKey_Oem102},
    };
    for (const key_pair& pair : keys) {
        if (pair.key == key) {
            return pair.imgui;
        }
    }
    return ImGuiKey_None;
}

e_key_mode keyboard_module_t::key_mods() {
    const int mods = ui::imgui_key_mods();
    int result = KEY_MOD_NONE;
    result |= (mods & ImGuiMod_Shift) ? KEY_MOD_SHIFT : 0;
    result |= (mods & ImGuiMod_Ctrl) ? KEY_MOD_CTRL : 0;
    result |= (mods & ImGuiMod_Alt) ? KEY_MOD_ALT : 0;
    result |= (mods & ImGuiMod_Super) ? KEY_MOD_GUI : 0;
    return (e_key_mode)result;
}

void keyboard_module_t::feed_imgui_key(const SDL_KeyboardEvent& event, bool down) {
    const Uint16 mod = event.keysym.mod;
    ui::imgui_io_modifiers((mod & KMOD_CTRL) != 0, (mod & KMOD_SHIFT) != 0, (mod & KMOD_ALT) != 0,
      (mod & KMOD_GUI) != 0);
    const e_key game_key = (e_key)platform.key_from_scancode(event.keysym.scancode);
    const ImGuiKey key = game_key != KEY_NONE
                           ? imgui_key(game_key)
                           : ImGui_ImplSDL2_KeyEventToImGuiKey(event.keysym.sym, event.keysym.scancode);
    if (key != ImGuiKey_None) {
        ui::imgui_io_key(key, down);
    }
}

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

static scroll_t::arrow_dir hotkey_arrow_dir(e_hotkey_action action) {
    switch (action) {
    case HOTKEY_ARROW_DOWN:
        return scroll_t::arrow_dir::down;
    case HOTKEY_ARROW_LEFT:
        return scroll_t::arrow_dir::left;
    case HOTKEY_ARROW_RIGHT:
        return scroll_t::arrow_dir::right;
    default:
        return scroll_t::arrow_dir::up;
    }
}

static void hotkey_fire(const hotkey_mapping& mapping, e_hotkey_window window) {
    const int a = mapping.action;
    if (mapping.advisor != ADVISOR_NONE) {
        events::emit(event_show_advisor{mapping.advisor});
        return;
    }
    if (mapping.building != BUILDING_NONE) {
        events::emit(event_city_building_mode{mapping.building});
        return;
    }
    if (mapping.overlay != OVERLAY_NONE) {
        events::emit(event_hotkey_overlay{mapping.overlay});
        return;
    }

    switch (mapping.action) {
    case HOTKEY_TOGGLE_PAUSE:
        events::emit(event_toggle_pause{a});
        break;
    case HOTKEY_TOGGLE_OVERLAY:
        events::emit(event_toggle_overlay{a});
        break;
    case HOTKEY_TOGGLE_FLAT_BUILDINGS:
        events::emit(event_toggle_flat_buildings{a});
        break;
    case HOTKEY_CYCLE_LEGION:
        events::emit(event_toggle_legion{a});
        break;
    case HOTKEY_INCREASE_GAME_SPEED:
        events::emit(event_change_gamespeed{true});
        break;
    case HOTKEY_DECREASE_GAME_SPEED:
        events::emit(event_change_gamespeed{false});
        break;
    case HOTKEY_ROTATE_MAP_LEFT:
    case HOTKEY_ROTATE_MAP_RIGHT:
        events::emit(event_rotate_map{a});
        break;
    case HOTKEY_ROTATE_MAP_NORTH:
        events::emit(event_rotate_map_reset{a});
        break;
    case HOTKEY_EDITOR_TOGGLE_BATTLE_INFO:
        events::emit(event_editor_toggle_battle_info{a});
        break;
    case HOTKEY_LOAD_FILE:
        if (editor_is_active()) {
            events::emit(event_load_scenario{a});
        } else {
            events::emit(event_load_city{a});
        }
        break;
    case HOTKEY_SAVE_FILE:
        if (editor_is_active()) {
            events::emit(event_save_scenario{a});
        } else {
            events::emit(event_save_city{a});
        }
        break;
    case HOTKEY_QUICKSAVE:
        events::emit(event_quicksave{a});
        break;
    case HOTKEY_QUICKLOAD:
        events::emit(event_quickload{a});
        break;
    case HOTKEY_ROTATE_BUILDING:
        events::emit(event_rotate_building{a});
        break;
    case HOTKEY_CHANGE_BUILDING_VARIANT:
        events::emit(event_change_building_variant{a});
        break;
    case HOTKEY_GO_TO_BOOKMARK_1:
    case HOTKEY_GO_TO_BOOKMARK_2:
    case HOTKEY_GO_TO_BOOKMARK_3:
    case HOTKEY_GO_TO_BOOKMARK_4:
        events::emit(event_goto_bookmark{a - HOTKEY_GO_TO_BOOKMARK_1});
        break;
    case HOTKEY_SET_BOOKMARK_1:
    case HOTKEY_SET_BOOKMARK_2:
    case HOTKEY_SET_BOOKMARK_3:
    case HOTKEY_SET_BOOKMARK_4:
        events::emit(event_set_bookmark{a - HOTKEY_SET_BOOKMARK_1});
        break;
    case HOTKEY_CENTER_WINDOW:
        events::emit(event_app_center_screen{a});
        break;
    case HOTKEY_TOGGLE_FULLSCREEN:
        events::emit(event_app_toggle_fullscreen{a});
        break;
    case HOTKEY_SAVE_SCREENSHOT:
        events::emit(event_app_screenshot{a});
        break;
    case HOTKEY_SAVE_CITY_SCREENSHOT:
        events::emit(event_app_city_screenshot{a});
        break;
    case HOTKEY_COPY_BUILD:
        events::emit(event_copy_build_from_cursor{1});
        break;
    case HOTKEY_DEBUG_RENDER_UP:
        events::emit(event_debug_render_change{1});
        break;
    case HOTKEY_DEBUG_RENDER_DOWN:
        events::emit(event_debug_render_change{-1});
        break;
    case HOTKEY_LEGION_CHARGE:
    case HOTKEY_LEGION_RETURN_TO_FORT:
    case HOTKEY_LEGION_HOLD_LOOSE:
    case HOTKEY_LEGION_MOP_UP:
    case HOTKEY_LEGION_ENGAGE:
    case HOTKEY_LEGION_TOGGLE_LAYOUT:
    case HOTKEY_LEGION_HOLD_TIGHT:
        window_city_military_order(mapping.action, window == HOTKEY_WINDOW_LEGION_INFO);
        break;
    case HOTKEY_TRANSPORT_HOLD:
    case HOTKEY_TRANSPORT_EVADE:
    case HOTKEY_TRANSPORT_TO_LEGION:
    case HOTKEY_TRANSPORT_REPAIR:
    case HOTKEY_TRANSPORT_RETURN:
        window_city_transport_order(mapping.action, window == HOTKEY_WINDOW_TRANSPORT_INFO);
        break;
    case HOTKEY_WARSHIP_HOLD:
    case HOTKEY_WARSHIP_PATROL:
    case HOTKEY_WARSHIP_HUNT:
    case HOTKEY_WARSHIP_REPAIR:
    case HOTKEY_WARSHIP_RETURN:
        window_city_warship_order(mapping.action, window == HOTKEY_WINDOW_WARSHIP_INFO);
        break;
    default:
        break;
    }
}

static e_hotkey_window hotkey_current_window() {
    const xstring id = window_get_id();
    if (id == "window_city") {
        return HOTKEY_WINDOW_CITY;
    }
    switch (city_mode_active().mode) {
    case CITY_MODE_LEGION:
        return HOTKEY_WINDOW_LEGION;
    case CITY_MODE_TRANSPORT:
        return HOTKEY_WINDOW_TRANSPORT;
    case CITY_MODE_WARSHIP:
        return HOTKEY_WINDOW_WARSHIP;
    default:
        break;
    }
    if (id == "window_building_info") {
        object_info& info = common_info_window::get_object_info();
        if (info.ui == &batalion_infow) {
            return HOTKEY_WINDOW_LEGION_INFO;
        }
        if (!info.figure_ids.empty()) {
            figure* f = info.figure_get();
            if (smart_cast<figure_warship>(f)) {
                return HOTKEY_WINDOW_WARSHIP_INFO;
            }
            if (smart_cast<figure_transport_ship>(f)) {
                return HOTKEY_WINDOW_TRANSPORT_INFO;
            }
        }
    }
    if (js_window_registry::instance().is_advisor_window(id)) {
        return HOTKEY_WINDOW_ADVISORS;
    }
    return HOTKEY_WINDOW_OTHER;
}

static void hotkey_handle_key(e_key key, e_key_mode modifiers, bool pressed, bool repeat) {
    if (g_window_manager.window_is("window_hotkey_editor")) {
        events::emit(event_hotkey_editor_key{key, modifiers, pressed});
        return;
    }

    const e_hotkey_window window = hotkey_current_window();
    const hotkey_match matched = hotkey_bindings().match(key, modifiers, pressed, repeat, window);
    for (e_hotkey_action arrow : matched.arrows) {
        scroll_state().arrow(hotkey_arrow_dir(arrow), pressed);
    }
    if (matched.enter) {
        hotkey_state().enter_pressed = 1;
    }
    if (matched.escape) {
        hotkey_state().escape_pressed = 1;
    }
    for (const hotkey_mapping* mapping : matched.fired) {
        hotkey_fire(*mapping, window);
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
                ui::imgui_io_mouse_button(1, true);
                return;
            }
            event->keysym.scancode = SDL_SCANCODE_ESCAPE;
        } else if (event->keysym.sym == SDLK_AC_BACK) {
            event->keysym.scancode = SDL_SCANCODE_ESCAPE;
        }
        break;
    }

    feed_imgui_key(*event, true);
}

void keyboard_module_t::process_hotkeys() {
    if (debug_windows().console) {
        return;
    }
    const e_key_mode mod = key_mods();
    for (int k = KEY_NONE + 1; k < KEY_MAX_ITEMS; ++k) {
        const e_key key = (e_key)k;
        const ImGuiKey ikey = imgui_key(key);
        if (ikey == ImGuiKey_None) {
            continue;
        }
        const bool pressed = ui::imgui_key_pressed(ikey, false);
        const bool repeated = !pressed && ui::imgui_key_pressed(ikey, true);
        if ((pressed || repeated) && !is_typing_key(key, mod)) {
            hotkey_handle_key(key, mod, true, repeated);
        }
        if (ui::imgui_key_released(ikey)) {
            hotkey_handle_key(key, mod, false, false);
        }
    }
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
        ui::imgui_io_mouse_button(1, false);
        return;
    }

    feed_imgui_key(*event, false);
}

void keyboard_module_t::handle_text(SDL_Event* event) {
    if (SDL_TEXTINPUT != event->type) {
        return;
    }

    SDL_TextInputEvent* text_event = &event->text;
    ui::imgui_io_text(text_event->text);
    keyboard().set_text(text_event->text);
}

void ANK_REGISTER_APPLICATION_MODULE(register_keyboard_module) {
    static keyboard_module_t kb;
    g_app.register_keyboard_event_handler([&](void* ev) { kb.handle_key_down((SDL_Event*)ev); });
    g_app.register_keyboard_event_handler([&](void* ev) { kb.handle_key_up((SDL_Event*)ev); });
    g_app.register_keyboard_event_handler([&](void* ev) { kb.handle_text((SDL_Event*)ev); });
    frame_events().on_input.add([&]() { kb.process_hotkeys(); });
}
