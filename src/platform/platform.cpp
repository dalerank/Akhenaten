#include "platform.h"
#include "platform/screen.h"
#include "js/js_register.h"
#include "core/bstring.h"
#include "core/log.h"
#include "platform/arguments.h"
#include "graphics/screen.h"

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
