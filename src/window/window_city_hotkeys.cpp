#include "city/city.h"
#include "overlays/city_overlay.h"
#include "game/game_events.h"
#include "graphics/window.h"
#include "widget/city/flat_draw.h"
#include "window/window_city.h"

static void city_hotkeys_subscribe_events() {
    events::subscribe([](event_hotkey_overlay ev) {
        const e_overlay overlay = (e_overlay)ev.value;

        if (g_window_manager.window_is("window_city_military")) {
            window_city_show();
        }

        if (view_overlay().current == overlay) {
            view_overlay().set(OVERLAY_NONE);
        } else {
            view_overlay().set(overlay);
        }
    });

    events::subscribe([](event_toggle_overlay ev) {
        if (g_window_manager.window_is("window_city_military")) {
            window_city_show();
        }
        view_overlay().toggle();
    });

    events::subscribe([](event_toggle_flat_buildings) {
        if (!g_window_manager.window_is("window_city") && !g_window_manager.window_is("window_city_military")) {
            return;
        }
        city_flat_view_toggle();
    });
}

static events::session_subscriber g_city_hotkeys_session(&city_hotkeys_subscribe_events);
