#include "window_city.h"
#include "window_city_military.h"
#include "city/city_warnings.h"
#include "widget/widget_city.h"
#include "widget/widget_minimap.h"
#include "widget/sidebar/common.h"
#include "widget/widget_sidebar.h"
#include "widget/widget_figure_follow.h"
#include "graphics/window.h"
#include "js/js_register.h"
#include "grid/point.h"
#include "figure/formation.h"
#include "figure/figure.h"
#include "city/object_info.h"
#include "window/window_info.h"
#include "sound/sound.h"

static int selected_legion_formation_id;

void draw_foreground_military(int) {
    js_call_event_handlers("top_menu_draw", {});
    window_city_draw();
    widget_sidebar_city_draw_foreground_military();
    window_city::instance().draw_paused_panel();
    window_city_draw_time_left_panel();
    figure_follow().draw_panel();
}

void window_city_military_show(int legion_formation_id) {
    selected_legion_formation_id = legion_formation_id;

    static window_type window = {"window_city_military",
      [](int flags) { window_city::instance().draw_background(flags); }, draw_foreground_military,
      [](auto m, auto h) {
          window_city_handle_hotkeys(h);
          if (figure_follow().handle_escape(h) || figure_follow().handle_mouse(m)) {
              return;
          }
          screen_city().handle_input_military(m, h, selected_legion_formation_id);
      },
      [](auto c) { screen_city().draw_tooltip(c); }};
    window.sim_time_runs = true;
    window.city_sounds = true;

    window_show(&window);
}

static e_formation_layout legion_order_layout(const formation* m, e_hotkey_action action) {
    const bool charioteer = m->figure_type == FIGURE_FCHARIOTEER;
    const bool alternate = m->layout == FORMATION_DOUBLE_LINE_2 || m->layout == FORMATION_SINGLE_LINE_2;
    switch (action) {
    case HOTKEY_LEGION_CHARGE:
        return charioteer ? FORMATION_COLUMN : FORMATION_LAYOUT_COUNT;
    case HOTKEY_LEGION_HOLD_LOOSE:
        if (charioteer) {
            return FORMATION_LAYOUT_COUNT;
        }
        return alternate ? FORMATION_SINGLE_LINE_2 : FORMATION_SINGLE_LINE_1;
    case HOTKEY_LEGION_HOLD_TIGHT:
        return alternate ? FORMATION_DOUBLE_LINE_2 : FORMATION_DOUBLE_LINE_1;
    case HOTKEY_LEGION_ENGAGE:
        return FORMATION_CHARGE;
    case HOTKEY_LEGION_MOP_UP:
        return FORMATION_MOP_UP;
    case HOTKEY_LEGION_TOGGLE_LAYOUT:
        switch (m->layout) {
        case FORMATION_DOUBLE_LINE_1:
            return FORMATION_DOUBLE_LINE_2;
        case FORMATION_DOUBLE_LINE_2:
            return FORMATION_DOUBLE_LINE_1;
        case FORMATION_SINGLE_LINE_1:
            return FORMATION_SINGLE_LINE_2;
        case FORMATION_SINGLE_LINE_2:
            return FORMATION_SINGLE_LINE_1;
        default:
            return FORMATION_LAYOUT_COUNT;
        }
    default:
        return FORMATION_LAYOUT_COUNT;
    }
}

void window_city_military_order(e_hotkey_action action, bool from_info) {
    int formation_id = selected_legion_formation_id;
    if (from_info) {
        figure* f = common_info_window::get_object_info().figure_get();
        formation_id = f ? f->formation_id : 0;
    }
    if (formation_id <= 0) {
        return;
    }

    formation* m = formations().get(formation_id);
    if (!m || !m->in_use || !m->own_batalion || !m->num_figures || m->in_distant_battle || m->request_event_id >= 0) {
        return;
    }

    if (action == HOTKEY_LEGION_RETURN_TO_FORT) {
        if (!m->is_at_fort) {
            m->return_home();
            window_city_show();
        }
        return;
    }

    const e_formation_layout layout = legion_order_layout(m, action);
    if (layout == FORMATION_LAYOUT_COUNT) {
        return;
    }

    m->change_layout(layout);
    if (!from_info) {
        return;
    }
    if (layout == FORMATION_MOP_UP) {
        window_city_show();
    } else {
        window_city_military_show(formation_id);
    }
}
