#include "debug_console.h"

#include "das/das_debugger.h"
#include "das/das_mcp.h"
#include "das/das_vm.h"
#include "game/script_event.h"
#include "core/script_native.h"
#include "core/script_struct.h"
#include "game/game_events.h"

ANK_REGISTER_STRUCT_WRITER(event_draw_debug_properties, reserved);

bool __game_debug_properties() {
    return debug_windows().properties;
}
ANK_FUNCTION(__game_debug_properties)

void __game_set_debug_properties(bool v) {
    debug_windows().properties = v;
}
ANK_FUNCTION(__game_set_debug_properties)

bool __game_debug_terrain_paint() {
    return debug_windows().terrain_paint;
}
ANK_FUNCTION(__game_debug_terrain_paint)

void __game_set_debug_terrain_paint(bool v) {
    debug_windows().terrain_paint = v;
}
ANK_FUNCTION(__game_set_debug_terrain_paint)

bool __game_perfmon() {
    return debug_windows().perfmon;
}
ANK_FUNCTION(__game_perfmon)

void __game_set_perfmon(bool v) {
    debug_windows().perfmon = v;
}
ANK_FUNCTION(__game_set_perfmon)

bool __game_memorymon() {
    return debug_windows().memorymon;
}
ANK_FUNCTION(__game_memorymon)

void __game_set_memorymon(bool v) {
    debug_windows().memorymon = v;
}
ANK_FUNCTION(__game_set_memorymon)

bool __game_das_debugger_available() {
    return das_debugger_t::available();
}
ANK_FUNCTION(__game_das_debugger_available)

bool __game_das_debugger() {
    return das_debugger().is_on();
}
ANK_FUNCTION(__game_das_debugger)

void __game_set_das_debugger(bool v) {
    das_vm().request_debugger(v);
}
ANK_FUNCTION(__game_set_das_debugger)

bool __game_mcp_available() {
    return das_mcp_t::available();
}
ANK_FUNCTION(__game_mcp_available)

bool __game_mcp() {
    return das_mcp().is_on();
}
ANK_FUNCTION(__game_mcp)

void __game_set_mcp(bool v) {
    das_mcp().request(v);
}
ANK_FUNCTION(__game_set_mcp)

ANK_REGISTER_PROPS_ITERATOR(draw_debug_properties_handler);
void draw_debug_properties_handler(bool header) {
    if (header) {
        return;
    }

    script_permanent_callback_t("event_draw_debug_properties", event_draw_debug_properties{});
}
