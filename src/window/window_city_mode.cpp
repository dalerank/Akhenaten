#include "window/window_city_mode.h"

#include "graphics/window.h"
#include "js/js_register.h"
#include "widget/widget_city.h"
#include "widget/widget_figure_follow.h"
#include "widget/widget_sidebar.h"
#include "window/window_city.h"

static city_mode_t g_city_mode;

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

static bool city_mode_follows_figure(e_city_mode mode) {
    return mode != CITY_MODE_TRANSPORT;
}

static void city_mode_draw_foreground(e_city_mode mode) {
    js_call_event_handlers("top_menu_draw", {});
    window_city_draw();
    if (mode == CITY_MODE_LEGION) {
        widget_sidebar_city_draw_foreground_military();
    } else {
        widget_sidebar_city_draw_foreground();
    }
    window_city::instance().draw_paused_panel();
    window_city_draw_time_left_panel();
    if (city_mode_follows_figure(mode)) {
        figure_follow().draw_panel();
    }
}

static void city_mode_handle_input(e_city_mode mode, const mouse* m, const hotkeys* h) {
    window_city_handle_hotkeys(h);
    if (city_mode_follows_figure(mode) && (figure_follow().handle_escape(h) || figure_follow().handle_mouse(m))) {
        return;
    }

    const city_mode_t& selected = city_mode_selected();
    switch (mode) {
    case CITY_MODE_LEGION:
        screen_city().handle_input_military(m, h, selected.target_id);
        break;
    case CITY_MODE_WARSHIP:
        screen_city().handle_input_warship(m, h, selected.target_id);
        break;
    case CITY_MODE_TRANSPORT:
        screen_city().handle_input_transport(m, h, selected.target_id, selected.pick);
        break;
    default:
        break;
    }
}

void window_city_mode_show(const city_mode_t& mode) {
    const bool switching_mode = city_mode_active().mode != CITY_MODE_NORMAL;
    g_city_mode = mode;

    const e_city_mode kind = mode.mode;
    window_type window = {city_mode_window_id(kind), [](int flags) { window_city::instance().draw_background(flags); },
      [kind](int) { city_mode_draw_foreground(kind); },
      [kind](const mouse* m, const hotkeys* h) { city_mode_handle_input(kind, m, h); },
      [](tooltip_context* c) { screen_city().draw_tooltip(c); }};
    window.sim_time_runs = kind != CITY_MODE_TRANSPORT;
    window.city_sounds = kind != CITY_MODE_TRANSPORT;

    if (switching_mode) {
        window_replace_top(&window);
    } else {
        window_show(&window);
    }
}
