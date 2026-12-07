#include "platform.h"
#include "platform/screen.h"
#include "js/js_register.h"
#include "core/bstring.h"
#include "core/log.h"
#include "platform/arguments.h"
#include "graphics/screen.h"
#include "input/keys.h"

#include <SDL.h>

#include <filesystem>

static_assert(sizeof(SDL_Event) <= sizeof(CoreEvent::storage),
              "CoreEvent storage is too small for SDL_Event");

void platform_resolve_user_directory(bstring512& dir);
uint32_t platform_init_sdl_flags();
void platform_post_hint_init();
void platform_setup_begin();
void platform_run_init_callback();
void platform_run_per_frame_callback();
int platform_poll_event(CoreEvent* event);
pcstr platform_request_initial_data_directory();
void platform_append_startup_log(pcstr message);
void platform_hide_startup_log();
bool platform_run_main_loop(platform_pump_frame_cb pump_frame, platform_should_continue_cb should_continue);
void platform_show_virtual_keyboard(const uint8_t *text, int max_length);
void platform_hide_virtual_keyboard(void);

int platform_sdl_version_at_least(int major, int minor, int patch) {
    SDL_version v;
    SDL_GetVersion(&v);
    return SDL_VERSIONNUM(v.major, v.minor, v.patch) >= SDL_VERSIONNUM(major, minor, patch);
}

static bool url_is_web_link(pcstr url) {
    if (!url) {
        return false;
    }
    if (SDL_strncasecmp(url, "https://", 8) != 0 && SDL_strncasecmp(url, "http://", 7) != 0) {
        return false;
    }
    for (pcstr p = url; *p; ++p) {
        const unsigned char c = (unsigned char)*p;
        if (c < 0x20 || c == 0x7f) {
            return false;
        }
    }
    return true;
}

void platform_t::open_url(pcstr url) {
    if (!url_is_web_link(url)) {
        logs::warn("open_url: rejected %s", url ? url : "");
        return;
    }
    if (SDL_OpenURL(url) != 0) {
        logs::warn("open_url: %s failed: %s", url, SDL_GetError());
    }
}

uint32_t platform_t::sdl_init_flags() {
    return platform_init_sdl_flags();
}

void platform_t::post_hint_init() {
    platform_post_hint_init();
}

void platform_t::setup_begin() {
    platform_setup_begin();
}

void platform_t::init_callback() {
    platform_run_init_callback();
}

void platform_t::per_frame_callback() {
    platform_run_per_frame_callback();
}

int platform_t::poll_event(CoreEvent* event) {
    return platform_poll_event(event);
}

pcstr platform_t::request_initial_data_directory() {
    return platform_request_initial_data_directory();
}

void platform_t::append_startup_log(pcstr message) {
    platform_append_startup_log(message);
}

void platform_t::hide_startup_log() {
    platform_hide_startup_log();
}

bool platform_t::run_main_loop(platform_pump_frame_cb pump_frame, platform_should_continue_cb should_continue) {
    return platform_run_main_loop(pump_frame, should_continue);
}

void platform_t::screen_warp_mouse(int *x, int *y) {
    platform_screen().warp_mouse(x, y);
}

void platform_t::show_virtual_keyboard(const uint8_t *text, int max_length) {
    platform_show_virtual_keyboard(text, max_length);
}

void platform_t::hide_virtual_keyboard() {
    platform_hide_virtual_keyboard();
}

namespace {

    struct scancode_key {
        SDL_Scancode scancode;
        e_key key;
    };

    constexpr scancode_key scancode_keys[] = {
      {SDL_SCANCODE_A, KEY_A},
      {SDL_SCANCODE_B, KEY_B},
      {SDL_SCANCODE_C, KEY_C},
      {SDL_SCANCODE_D, KEY_D},
      {SDL_SCANCODE_E, KEY_E},
      {SDL_SCANCODE_F, KEY_F},
      {SDL_SCANCODE_G, KEY_G},
      {SDL_SCANCODE_H, KEY_H},
      {SDL_SCANCODE_I, KEY_I},
      {SDL_SCANCODE_J, KEY_J},
      {SDL_SCANCODE_K, KEY_K},
      {SDL_SCANCODE_L, KEY_L},
      {SDL_SCANCODE_M, KEY_M},
      {SDL_SCANCODE_N, KEY_N},
      {SDL_SCANCODE_O, KEY_O},
      {SDL_SCANCODE_P, KEY_P},
      {SDL_SCANCODE_Q, KEY_Q},
      {SDL_SCANCODE_R, KEY_R},
      {SDL_SCANCODE_S, KEY_S},
      {SDL_SCANCODE_T, KEY_T},
      {SDL_SCANCODE_U, KEY_U},
      {SDL_SCANCODE_V, KEY_V},
      {SDL_SCANCODE_W, KEY_W},
      {SDL_SCANCODE_X, KEY_X},
      {SDL_SCANCODE_Y, KEY_Y},
      {SDL_SCANCODE_Z, KEY_Z},
      {SDL_SCANCODE_1, KEY_1},
      {SDL_SCANCODE_2, KEY_2},
      {SDL_SCANCODE_3, KEY_3},
      {SDL_SCANCODE_4, KEY_4},
      {SDL_SCANCODE_5, KEY_5},
      {SDL_SCANCODE_6, KEY_6},
      {SDL_SCANCODE_7, KEY_7},
      {SDL_SCANCODE_8, KEY_8},
      {SDL_SCANCODE_9, KEY_9},
      {SDL_SCANCODE_0, KEY_0},
      {SDL_SCANCODE_RETURN, KEY_ENTER},
      {SDL_SCANCODE_ESCAPE, KEY_ESCAPE},
      {SDL_SCANCODE_BACKSPACE, KEY_BACKSPACE},
      {SDL_SCANCODE_TAB, KEY_TAB},
      {SDL_SCANCODE_SPACE, KEY_SPACE},
      {SDL_SCANCODE_MINUS, KEY_MINUS},
      {SDL_SCANCODE_EQUALS, KEY_EQUALS},
      {SDL_SCANCODE_LEFTBRACKET, KEY_LEFTBRACKET},
      {SDL_SCANCODE_RIGHTBRACKET, KEY_RIGHTBRACKET},
      {SDL_SCANCODE_BACKSLASH, KEY_BACKSLASH},
      {SDL_SCANCODE_SEMICOLON, KEY_SEMICOLON},
      {SDL_SCANCODE_APOSTROPHE, KEY_APOSTROPHE},
      {SDL_SCANCODE_GRAVE, KEY_GRAVE},
      {SDL_SCANCODE_COMMA, KEY_COMMA},
      {SDL_SCANCODE_PERIOD, KEY_PERIOD},
      {SDL_SCANCODE_SLASH, KEY_SLASH},
      {SDL_SCANCODE_F1, KEY_F1},
      {SDL_SCANCODE_F2, KEY_F2},
      {SDL_SCANCODE_F3, KEY_F3},
      {SDL_SCANCODE_F4, KEY_F4},
      {SDL_SCANCODE_F5, KEY_F5},
      {SDL_SCANCODE_F6, KEY_F6},
      {SDL_SCANCODE_F7, KEY_F7},
      {SDL_SCANCODE_F8, KEY_F8},
      {SDL_SCANCODE_F9, KEY_F9},
      {SDL_SCANCODE_F10, KEY_F10},
      {SDL_SCANCODE_F11, KEY_F11},
      {SDL_SCANCODE_F12, KEY_F12},
      {SDL_SCANCODE_INSERT, KEY_INSERT},
      {SDL_SCANCODE_HOME, KEY_HOME},
      {SDL_SCANCODE_PAGEUP, KEY_PAGEUP},
      {SDL_SCANCODE_DELETE, KEY_DELETE},
      {SDL_SCANCODE_END, KEY_END},
      {SDL_SCANCODE_PAGEDOWN, KEY_PAGEDOWN},
      {SDL_SCANCODE_RIGHT, KEY_RIGHT},
      {SDL_SCANCODE_LEFT, KEY_LEFT},
      {SDL_SCANCODE_DOWN, KEY_DOWN},
      {SDL_SCANCODE_UP, KEY_UP},
      {SDL_SCANCODE_KP_ENTER, KEY_ENTER},
      {SDL_SCANCODE_KP_1, KEY_KP_1},
      {SDL_SCANCODE_KP_2, KEY_KP_2},
      {SDL_SCANCODE_KP_3, KEY_KP_3},
      {SDL_SCANCODE_KP_4, KEY_KP_4},
      {SDL_SCANCODE_KP_5, KEY_KP_5},
      {SDL_SCANCODE_KP_6, KEY_KP_6},
      {SDL_SCANCODE_KP_7, KEY_KP_7},
      {SDL_SCANCODE_KP_8, KEY_KP_8},
      {SDL_SCANCODE_KP_9, KEY_KP_9},
      {SDL_SCANCODE_KP_0, KEY_KP_0},
      {SDL_SCANCODE_KP_PERIOD, KEY_KP_PERIOD},
      {SDL_SCANCODE_KP_PLUS, KEY_KP_PLUS},
      {SDL_SCANCODE_KP_MINUS, KEY_KP_MINUS},
      {SDL_SCANCODE_KP_MULTIPLY, KEY_KP_MULTIPLY},
      {SDL_SCANCODE_KP_DIVIDE, KEY_KP_DIVIDE},
      {SDL_SCANCODE_NONUSBACKSLASH, KEY_NON_US},
    };

} // namespace

int platform_t::key_from_scancode(int scancode) {
    for (const scancode_key& entry : scancode_keys) {
        if (entry.scancode == scancode) {
            return entry.key;
        }
    }
    return KEY_NONE;
}

int platform_t::scancode_from_key(int key) {
    for (const scancode_key& entry : scancode_keys) {
        if (entry.key == key) {
            return entry.scancode;
        }
    }
    return SDL_SCANCODE_UNKNOWN;
}

bstring32 platform_t::key_name(int key) {
    return bstring32(SDL_GetKeyName(SDL_GetKeyFromScancode((SDL_Scancode)scancode_from_key(key))));
}

int platform_t::key_modifiers(int sdl_mod) {
    int key_mod = KEY_MOD_NONE;
    if (sdl_mod & KMOD_SHIFT) {
        key_mod |= KEY_MOD_SHIFT;
    }
    if (sdl_mod & KMOD_CTRL) {
        key_mod |= KEY_MOD_CTRL;
    }
    if (sdl_mod & KMOD_ALT) {
        key_mod |= KEY_MOD_ALT;
    }
    if (sdl_mod & KMOD_GUI) {
        key_mod |= KEY_MOD_GUI;
    }
    return key_mod;
}

int platform_t::key_modifiers() {
    return key_modifiers(SDL_GetModState());
}

void platform_t::set_text_input(bool active) {
    if constexpr (!(is_windows() || is_linux() || (is_macos() && !is_ios()))) {
        return;
    }
    if (active == (SDL_IsTextInputActive() == SDL_TRUE)) {
        return;
    }
    if (active) {
        SDL_StartTextInput();
    } else {
        SDL_StopTextInput();
    }
}

void platform_t::set_text_input_rect(int x, int y, int width, int height) {
    const int logical_w = screen_width();
    const int logical_h = screen_height();
    if (logical_w <= 0 || logical_h <= 0) {
        return;
    }
    const vec2i wsize = platform_screen().get_window_size();
    const float s = SDL_min((float)wsize.x / logical_w, (float)wsize.y / logical_h);
    const float ox = (wsize.x - logical_w * s) * 0.5f;
    const float oy = (wsize.y - logical_h * s) * 0.5f;
    SDL_Rect rect = {(int)(ox + x * s), (int)(oy + y * s), (int)(width * s), (int)(height * s)};
    SDL_SetTextInputRect(&rect);
}

bool platform_t::file_manager_should_case_correct_file() {
    const bool is_case_platform = !(is_windows() || is_android());
    return is_case_platform;
}

platform_t platform;

pcstr platform_t::user_directory() {
    static bstring512 udirectory;
    if (!udirectory.empty()) {
        return udirectory.c_str();
    }

    const xstring& override_dir = g_args.get_str("user_dir");
    if (!override_dir.empty()) {
        udirectory = override_dir.c_str();
    } else {
        platform_resolve_user_directory(udirectory);
    }

    std::error_code ec;
    std::filesystem::create_directories(udirectory.c_str(), ec);
    return udirectory.c_str();
}
