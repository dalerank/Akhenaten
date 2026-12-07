#include "window_city_transport.h"

#include "window_city.h"
#include "widget/widget_city.h"
#include "widget/widget_minimap.h"
#include "widget/sidebar/common.h"
#include "widget/widget_sidebar.h"
#include "graphics/window.h"
#include "js/js_game.h"
#include "grid/point.h"
#include "city/city_figures.h"
#include "city/object_info.h"
#include "figuretype/figure_transport_ship.h"
#include "window/window_info.h"

static int selected_transport_figure_id;
static e_transport_pick_mode selected_transport_pick_mode;

const e_transport_pick_mode_tokens_t ANK_CONFIG_ENUM(e_transport_pick_mode_tokens);

static void draw_foreground_transport(int) {
    js_call_event_handlers("top_menu_draw", {});
    window_city_draw();
    widget_sidebar_city_draw_foreground();
    window_city::instance().draw_paused_panel();
    window_city_draw_time_left_panel();
}

void window_city_transport_show(int transport_figure_id, e_transport_pick_mode mode) {
    selected_transport_figure_id = transport_figure_id;
    selected_transport_pick_mode = mode;

    static window_type window = {"window_city_transport",
      [](int flags) { window_city::instance().draw_background(flags); }, draw_foreground_transport,
      [](auto m, auto h) {
          window_city_handle_hotkeys(h);
          screen_city().handle_input_transport(m, h, selected_transport_figure_id, selected_transport_pick_mode);
      },
      [](auto c) { screen_city().draw_tooltip(c); }};

    window_show(&window);
}

e_transport_pick_mode window_city_transport_pick_mode() {
    return selected_transport_pick_mode;
}

int window_city_transport_figure_id() {
    return selected_transport_figure_id;
}

void window_city_transport_order(e_hotkey_action action, bool from_info) {
    const int figure_id
      = from_info ? common_info_window::get_object_info().figure_get()->id : selected_transport_figure_id;
    figure* f = ::figure_get(figure_id);
    figure_transport_ship* ship
      = (f && f->state == FIGURE_STATE_ALIVE) ? smart_cast<figure_transport_ship>(f) : nullptr;
    if (!ship) {
        return;
    }

    switch (action) {
    case HOTKEY_TRANSPORT_HOLD:
        ship->set_hold_order();
        window_city_transport_show(figure_id, TRANSPORT_PICK_MOVE);
        break;
    case HOTKEY_TRANSPORT_EVADE:
        ship->set_evade_order();
        window_city_show();
        break;
    case HOTKEY_TRANSPORT_TO_LEGION:
        if (ship->has_troops()) {
            window_city_transport_show(figure_id, TRANSPORT_PICK_LANDING);
        } else if (ship->can_embark()) {
            window_city_transport_show(figure_id, TRANSPORT_PICK_FORMATION);
        }
        break;
    case HOTKEY_TRANSPORT_REPAIR:
        if (!ship->base.damage) {
            return;
        }
        ship->set_repair_order();
        window_city_transport_show(figure_id, TRANSPORT_PICK_MOVE);
        break;
    case HOTKEY_TRANSPORT_RETURN:
        ship->return_to_wharf();
        window_city_show();
        break;
    default:
        break;
    }
}

void __window_city_transport_show(int transport_figure_id, int mode) {
    window_city_transport_show(transport_figure_id, (e_transport_pick_mode)mode);
}
ANK_FUNCTION_2(__window_city_transport_show)
