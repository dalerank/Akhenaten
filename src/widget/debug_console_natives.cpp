#include "debug_console.h"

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

ANK_REGISTER_PROPS_ITERATOR(draw_debug_properties_handler);
void draw_debug_properties_handler(bool header) {
    if (header) {
        return;
    }

    script_permanent_callback_t("event_draw_debug_properties", event_draw_debug_properties{});
}
