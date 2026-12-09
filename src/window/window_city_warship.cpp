#include "window_city_warship.h"

#include "window_city.h"
#include "window_city_mode.h"
#include "city/city_warnings.h"
#include "widget/widget_city.h"
#include "widget/widget_minimap.h"
#include "widget/sidebar/common.h"
#include "widget/widget_sidebar.h"
#include "widget/widget_figure_follow.h"
#include "graphics/window.h"
#include "js/js_register.h"
#include "grid/point.h"
#include "city/city_figures.h"
#include "city/object_info.h"
#include "figuretype/figure_war_ship.h"
#include "window/window_info.h"

static void draw_foreground_warship(int) {
    js_call_event_handlers("top_menu_draw", {});
    window_city_draw();
    widget_sidebar_city_draw_foreground();
    window_city::instance().draw_paused_panel();
    window_city_draw_time_left_panel();
    figure_follow().draw_panel();
}

void window_city_warship_show(int warship_figure_id) {
    city_mode_select({CITY_MODE_WARSHIP, warship_figure_id});

    static window_type window = {"window_city_warship",
      [](int flags) { window_city::instance().draw_background(flags); }, draw_foreground_warship,
      [](auto m, auto h) {
          window_city_handle_hotkeys(h);
          if (figure_follow().handle_escape(h) || figure_follow().handle_mouse(m)) {
              return;
          }
          screen_city().handle_input_warship(m, h, city_mode_selected().target_id);
      },
      [](auto c) { screen_city().draw_tooltip(c); }};
    window.sim_time_runs = true;
    window.city_sounds = true;

    window_show(&window);
}

void window_city_warship_order(e_hotkey_action action, bool from_info) {
    const int figure_id
      = from_info ? common_info_window::get_object_info().figure_get()->id : city_mode_selected().target_id;
    figure* f = ::figure_get(figure_id);
    figure_warship* ship = (f && f->state == FIGURE_STATE_ALIVE) ? smart_cast<figure_warship>(f) : nullptr;
    if (!ship) {
        return;
    }

    switch (action) {
    case HOTKEY_WARSHIP_HOLD:
        ship->set_order(figure_warship::e_order_hold_position);
        window_city_warship_show(figure_id);
        break;
    case HOTKEY_WARSHIP_PATROL:
        ship->set_order(figure_warship::e_order_engage_nearby);
        window_city_warship_show(figure_id);
        break;
    case HOTKEY_WARSHIP_HUNT:
        ship->set_order(figure_warship::e_order_seek_and_destroy);
        window_city_show();
        break;
    case HOTKEY_WARSHIP_REPAIR:
        if (!ship->base.damage) {
            return;
        }
        ship->set_order(figure_warship::e_order_repair);
        window_city_warship_show(figure_id);
        break;
    case HOTKEY_WARSHIP_RETURN:
        if (ship->action_state() == ACTION_20_WARSHIP_DOCKED) {
            return;
        }
        ship->set_order(figure_warship::e_order_goto_wharf);
        window_city_show();
        break;
    default:
        break;
    }
}
