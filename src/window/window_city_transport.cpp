#include "window_city_transport.h"

#include "window_city.h"
#include "js/js_game.h"
#include "grid/point.h"
#include "city/city_figures.h"
#include "city/object_info.h"
#include "figuretype/figure_transport_ship.h"
#include "window/window_info.h"

const e_transport_pick_mode_tokens_t ANK_CONFIG_ENUM(e_transport_pick_mode_tokens);

int window_city_transport_selected_ship() {
    const city_mode_t mode = city_mode_active();
    return mode.mode == CITY_MODE_TRANSPORT ? mode.target_id : 0;
}

void window_city_transport_order(e_hotkey_action action, bool from_info) {
    const int figure_id
      = from_info ? common_info_window::get_object_info().figure_get()->id : city_mode_selected().target_id;
    figure* f = ::figure_get(figure_id);
    figure_transport_ship* ship
      = (f && f->state == FIGURE_STATE_ALIVE) ? smart_cast<figure_transport_ship>(f) : nullptr;
    if (!ship) {
        return;
    }

    switch (action) {
    case HOTKEY_TRANSPORT_HOLD:
        ship->set_hold_order();
        window_city_mode_show({CITY_MODE_TRANSPORT, figure_id, TRANSPORT_PICK_MOVE});
        break;
    case HOTKEY_TRANSPORT_EVADE:
        ship->set_evade_order();
        window_city_show();
        break;
    case HOTKEY_TRANSPORT_TO_LEGION:
        if (ship->has_troops()) {
            window_city_mode_show({CITY_MODE_TRANSPORT, figure_id, TRANSPORT_PICK_LANDING});
        } else if (ship->can_embark()) {
            window_city_mode_show({CITY_MODE_TRANSPORT, figure_id, TRANSPORT_PICK_FORMATION});
        }
        break;
    case HOTKEY_TRANSPORT_REPAIR:
        if (!ship->base.damage) {
            return;
        }
        ship->set_repair_order();
        window_city_mode_show({CITY_MODE_TRANSPORT, figure_id, TRANSPORT_PICK_MOVE});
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
    window_city_mode_show({CITY_MODE_TRANSPORT, transport_figure_id, (e_transport_pick_mode)mode});
}
ANK_FUNCTION_2(__window_city_transport_show)
