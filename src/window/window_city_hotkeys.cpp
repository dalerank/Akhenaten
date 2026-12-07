#include "city/city.h"
#include "overlays/city_overlay.h"
#include "game/game_events.h"
#include "graphics/window.h"
#include "widget/city/flat_draw.h"
#include "window/window_city.h"

static void city_hotkeys_subscribe_events() {
    events::subscribe([](event_hotkey_overlay ev) {
        e_overlay overlay = OVERLAY_NONE;
        switch (ev.value) {
        case HOTKEY_SHOW_OVERLAY_WATER:
            overlay = OVERLAY_WATER;
            break;
        case HOTKEY_SHOW_OVERLAY_FIRE:
            overlay = OVERLAY_FIRE;
            break;
        case HOTKEY_SHOW_OVERLAY_DAMAGE:
            overlay = OVERLAY_DAMAGE;
            break;
        case HOTKEY_SHOW_OVERLAY_CRIME:
            overlay = OVERLAY_CRIME;
            break;
        case HOTKEY_SHOW_OVERLAY_PROBLEMS:
            overlay = OVERLAY_PROBLEMS;
            break;
        case HOTKEY_SHOW_OVERLAY_TAX_INCOME:
            overlay = OVERLAY_TAX_INCOME;
            break;
        case HOTKEY_SHOW_OVERLAY_MALARIA_RISK:
            overlay = OVERLAY_MALARIA_RISK;
            break;
        case HOTKEY_SHOW_OVERLAY_DISEASE:
            overlay = OVERLAY_DISEASE;
            break;
        case HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS:
            overlay = OVERLAY_HIDE_CLIFFS;
            break;
        }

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
