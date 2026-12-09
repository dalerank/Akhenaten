#include "window/window_city_mode.h"

#include "graphics/window.h"

static city_mode_t g_city_mode;

void city_mode_select(const city_mode_t& mode) {
    g_city_mode = mode;
}

const city_mode_t& city_mode_selected() {
    return g_city_mode;
}

city_mode_t city_mode_active() {
    if (g_city_mode.mode != CITY_MODE_NORMAL && g_window_manager.window_is(city_mode_window_id(g_city_mode.mode))) {
        return g_city_mode;
    }
    return {};
}

xstring city_mode_window_id(e_city_mode mode) {
    switch (mode) {
    case CITY_MODE_LEGION:
        return "window_city_military";
    case CITY_MODE_WARSHIP:
        return "window_city_warship";
    case CITY_MODE_TRANSPORT:
        return "window_city_transport";
    default:
        return "window_city";
    }
}
