#include "city/constants.h"
#include "game/game_pace.h"
#include "js/js_game.h"
#include "game/difficulty.h"
#include "game/game_config.h"
#include "platform/renderer.h"
#include "dev/debug.h"
#include "core/profiler.h"
#include "graphics/screen.h"
#include "editor/tool.h"

void ank_global_obj_bind_field(js_State *J, js_StringNode name, vec2i *ptr) {
    J->newobject();
    ank_global_obj_bind_field(J, js_intern("x"), &ptr->x);
    ank_global_obj_bind_field(J, js_intern("y"), &ptr->y);
    js_setproperty(J, -2, name);
}

void ank_global_obj_bind_field(js_State *J, js_StringNode name, tile2i *ptr) {
    J->newobject();
    ank_global_obj_bind_field(J, js_intern("x"), ptr->private_access(_X));
    ank_global_obj_bind_field(J, js_intern("y"), ptr->private_access(_Y));
    ank_global_obj_bind_field(J, js_intern("grid_offset"), ptr->private_access(_GRID_OFFSET));
    ank_global_obj_bind_field(J, js_intern("abs_x"), ptr->private_access(_ABS_X));
    ank_global_obj_bind_field(J, js_intern("abs_y"), ptr->private_access(_ABS_Y));
    js_setproperty(J, -2, name);
}

ANK_GLOBAL_OBJECT(screen_state(), __screen, width, height, dialog_offset);

bool __game_paused() {
    return game_pace().paused;
}
ANK_FUNCTION(__game_paused)

void __game_set_paused(bool v) {
    game_pace().paused = v;
}
ANK_FUNCTION_1(__game_set_paused)

bool __game_pause_allow() {
    return game_pace().pause_allow;
}
ANK_FUNCTION(__game_pause_allow)

void __game_set_pause_allow(bool v) {
    game_pace().pause_allow = v;
}
ANK_FUNCTION_1(__game_set_pause_allow)

int __game_tick_timer_ms() {
    return game_pace().tick_timer_ms;
}
ANK_FUNCTION(__game_tick_timer_ms)

void __game_set_tick_timer_ms(int ms) {
    game_pace().tick_timer_ms = ms;
}
ANK_FUNCTION_1(__game_set_tick_timer_ms)

int __game_difficulty() { return difficulty().get(); }
ANK_FUNCTION(__game_difficulty)

bool __game_mission_options_locked() {
    return difficulty().options_locked;
}
ANK_FUNCTION(__game_mission_options_locked)

void __game_set_mission_options_locked(bool locked) {
    difficulty().options_locked = locked;
}
ANK_FUNCTION_1(__game_set_mission_options_locked)

void __game_decrease_difficulty() {
    difficulty().decrease();
}
ANK_FUNCTION(__game_decrease_difficulty)

void __game_increase_difficulty() {
    difficulty().increase();
}
ANK_FUNCTION(__game_increase_difficulty)

bool __game_is_fullscreen_only() { return g_render.is_fullscreen_only(); }
ANK_FUNCTION(__game_is_fullscreen_only)

void __editor_tool_deactivate() { editor_tool().deactivate(); }
ANK_FUNCTION(__editor_tool_deactivate)

int __game_debug_render_mode() { return debug_render_mode(); }
ANK_FUNCTION(__game_debug_render_mode)

void __game_set_debug_render_mode(int mode) { set_debug_render_mode((e_debug_render)mode); }
ANK_FUNCTION_1(__game_set_debug_render_mode)

pcstr __game_debug_render_mode_name() {
    xstring name = debug_render_mode_name();
    return name.empty() ? "" : name.c_str();
}
ANK_FUNCTION(__game_debug_render_mode_name)

void __game_set_debug_render_mode_name(pcstr name) { set_debug_render_mode_name(name ? name : ""); }
ANK_FUNCTION_1(__game_set_debug_render_mode_name)
