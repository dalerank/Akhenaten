#include "platform.h"

#include "core/script_native.h"
#include "core/bstring.h"
#include "core/profiler.h"
#include "game/game_config.h"
#include "platform/arguments.h"
#include "platform/renderer.h"
#include "platform/screen.h"

void __platform_open_url(pcstr url) {
    platform.open_url(url);
}
ANK_FUNCTION(__platform_open_url)

xstring __platform_name() {
    return platform.name();
}
ANK_FUNCTION(__platform_name)

bool __platform_is_windows() {
    return platform.is_windows();
}
ANK_FUNCTION(__platform_is_windows)

int display_options_video_modes_count() {
    return (int)get_video_modes().size();
}
ANK_FUNCTION(display_options_video_modes_count)

pcstr display_options_video_get_mode(int index) {
    static thread_local bstring128 buf;
    const auto modes = get_video_modes();
    if (index < 0 || index >= (int)modes.size()) {
        buf.clear();
        return "";
    }
    buf = modes[index].str.c_str();
    return buf.c_str();
}
ANK_FUNCTION(display_options_video_get_mode)

bool __display_options_is_fullscreen() {
    return platform_screen().is_window_fullscreen();
}
ANK_FUNCTION(__display_options_is_fullscreen)

// Resolution shown in the list: the fullscreen render resolution when fullscreen, else the window size.
vec2i __display_options_get_resolution() {
    const vec2i wsize = platform_screen().get_window_size();
    return platform_screen().render_base_size(wsize.x, wsize.y);
}
ANK_FUNCTION(__display_options_get_resolution)

void __display_options_set_fullscreen_resolution(int width, int height) {
    platform_screen().set_fullscreen_resolution({width, height});
}
ANK_FUNCTION(__display_options_set_fullscreen_resolution)

// The windowed size to use next time the game is windowed, without resizing anything now.
void __display_options_set_window_size_setting(int width, int height) {
    game_features::gameopt_display_size.set(vec2i{width, height});
    g_args.set_window_size({width, height});
}
ANK_FUNCTION(__display_options_set_window_size_setting)

xstring __display_options_video_driver_caption() {
    return get_video_driver();
}
ANK_FUNCTION(__display_options_video_driver_caption)

bool __display_options_can_choose_video_driver() {
    return !(platform.is_android() || platform.is_emscripten() || platform.is_ios() || platform.is_switch())
           && !g_render.is_fullscreen_only();
}
ANK_FUNCTION(__display_options_can_choose_video_driver)

int __display_options_video_drivers_count() {
    return (int)get_video_drivers(false).size();
}
ANK_FUNCTION(__display_options_video_drivers_count)

xstring __display_options_video_get_driver(int index) {
    const auto drivers = get_video_drivers(false);
    return index >= 0 && index < (int)drivers.size() ? drivers[index] : xstring();
}
ANK_FUNCTION(__display_options_video_get_driver)

xstring __display_options_saved_video_driver() {
    return g_args.with_saved_values().get_renderer();
}
ANK_FUNCTION(__display_options_saved_video_driver)

void __display_options_save_video_driver(pcstr name) {
    g_args.set_renderer(name);
    arguments::store(g_args);
}
ANK_FUNCTION(__display_options_save_video_driver)

bool __platform_is_android() {
    return platform.is_android();
}
ANK_FUNCTION(__platform_is_android)

int __display_options_get_scale() {
    return platform_screen().get_scale();
}
ANK_FUNCTION(__display_options_get_scale)

int __display_options_set_scale(int pct) {
    return platform_screen().scale_display(pct);
}
ANK_FUNCTION(__display_options_set_scale)

int __display_options_forced_cursor_scale() {
    return g_args.has_arg("cursor_scale_percentage") ? g_args.get_cursor_scale_percentage() : 0;
}
ANK_FUNCTION(__display_options_forced_cursor_scale)

void __display_options_save() {
    arguments::store(g_args);
}
ANK_FUNCTION(__display_options_save)

vec2i __display_options_get_window_size() {
    return platform_screen().get_window_size();
}
ANK_FUNCTION(__display_options_get_window_size)