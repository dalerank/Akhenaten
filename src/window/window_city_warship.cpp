#include "window_city_warship.h"

#include "window_city.h"
#include "window_city_mode.h"
#include "js/js_register.h"
#include "core/point.h"
#include "city/city_figures.h"
#include "city/object_info.h"
#include "figuretype/figure_war_ship.h"
#include "game/game_events.h"
#include "window/window_info.h"
#include "building/building_wharf.h"
#include "figuretype/figure_enemy_transport.h"
#include "figuretype/figure_enemy_warship.h"
#include "grid/building.h"
#include "grid/figure.h"
#include "grid/terrain.h"
#include "grid/water.h"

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
        events::emit(event_player_warship_set_order{figure_id, figure_warship::e_order_hold_position});
        window_city_mode_show({CITY_MODE_WARSHIP, figure_id});
        break;
    case HOTKEY_WARSHIP_PATROL:
        events::emit(event_player_warship_set_order{figure_id, figure_warship::e_order_engage_nearby});
        window_city_mode_show({CITY_MODE_WARSHIP, figure_id});
        break;
    case HOTKEY_WARSHIP_HUNT:
        events::emit(event_player_warship_set_order{figure_id, figure_warship::e_order_seek_and_destroy});
        window_city_show();
        break;
    case HOTKEY_WARSHIP_REPAIR:
        if (!ship->base.damage) {
            return;
        }
        events::emit(event_player_warship_set_order{figure_id, figure_warship::e_order_repair});
        window_city_mode_show({CITY_MODE_WARSHIP, figure_id});
        break;
    case HOTKEY_WARSHIP_RETURN:
        if (ship->action_state() == ACTION_20_WARSHIP_DOCKED) {
            return;
        }
        events::emit(event_player_warship_set_order{figure_id, figure_warship::e_order_goto_wharf});
        window_city_show();
        break;
    default:
        break;
    }
}

city_order_t window_city_warship_order_at(int warship_figure_id, tile2i tile) {
    figure* f = ::figure_get(warship_figure_id);
    if (!tile.valid() || !f || f->state != FIGURE_STATE_ALIVE || !smart_cast<figure_warship>(f)) {
        return {};
    }

    int target_id = map_figure_id_get(tile);
    while (target_id > 0) {
        figure* target = ::figure_get(target_id);
        if (target->state == FIGURE_STATE_ALIVE
            && (smart_cast<figure_enemy_transport>(target) || smart_cast<figure_enemy_warship>(target))) {
            return {CITY_ORDER_ATTACK, target_id, tile};
        }
        target_id = (target_id != target->next_figure) ? target->next_figure : 0;
    }

    int bid = map_building_at(tile);
    if (bid > 0) {
        building* b = ::building_get(bid);
        if (b && b->is_valid()) {
            building_wharf* wharf = building_wharf::of_type(b, BUILDING_WARSHIP_WHARF);
            if (wharf) {
                tile2i dock = wharf->get_water_access_tiles().point_a;
                if (dock.valid()) {
                    return {CITY_ORDER_MOOR, wharf->id(), dock};
                }
            }
        }
    }

    if (!map_terrain_is(tile, TERRAIN_WATER | TERRAIN_DEEPWATER) || map_terrain_is(tile, TERRAIN_BUILDING)) {
        return {};
    }
    return {CITY_ORDER_SAIL, 0, tile};
}

bool window_city_warship_click(int warship_figure_id, tile2i tile) {
    const city_order_t order = window_city_warship_order_at(warship_figure_id, tile);
    switch (order.kind) {
    case CITY_ORDER_ATTACK:
        events::emit(event_player_warship_attack{warship_figure_id, order.target_id});
        break;
    case CITY_ORDER_MOOR:
        events::emit(event_player_warship_move_to_wharf{warship_figure_id, order.target_id, order.tile});
        break;
    case CITY_ORDER_SAIL:
        events::emit(event_player_warship_move_to_tile{warship_figure_id, order.tile});
        break;
    default:
        break;
    }
    return true;
}

int window_city_warship_at(tile2i tile) {
    int figure_id = map_figure_id_get(tile);
    while (figure_id > 0) {
        figure* f = ::figure_get(figure_id);
        if (f->state == FIGURE_STATE_ALIVE && smart_cast<figure_warship>(f)) {
            return figure_id;
        }
        figure_id = (figure_id != f->next_figure) ? f->next_figure : 0;
    }
    return 0;
}
