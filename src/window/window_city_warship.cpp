#include "window_city_warship.h"

#include "window_city.h"
#include "window_city_mode.h"
#include "js/js_register.h"
#include "grid/point.h"
#include "city/city_figures.h"
#include "city/object_info.h"
#include "figuretype/figure_war_ship.h"
#include "window/window_info.h"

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
        window_city_mode_show({CITY_MODE_WARSHIP, figure_id});
        break;
    case HOTKEY_WARSHIP_PATROL:
        ship->set_order(figure_warship::e_order_engage_nearby);
        window_city_mode_show({CITY_MODE_WARSHIP, figure_id});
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
        window_city_mode_show({CITY_MODE_WARSHIP, figure_id});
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
