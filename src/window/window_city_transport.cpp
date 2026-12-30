#include "window_city_transport.h"

#include "window_city.h"
#include "core/script_native.h"
#include "core/point.h"
#include "city/city_figures.h"
#include "city/object_info.h"
#include "figuretype/figure_transport_ship.h"
#include "game/game_events.h"
#include "window/window_info.h"
#include "building/building_wharf.h"
#include "figure/formation.h"
#include "grid/building.h"
#include "grid/figure.h"
#include "grid/terrain.h"

const e_transport_pick_mode_tokens_t ANK_CONFIG_ENUM(e_transport_pick_mode_tokens);

int window_city_transport_selected_ship() {
    const city_mode_t mode = city_mode_active();
    return mode.mode == CITY_MODE_TRANSPORT ? mode.target_id : 0;
}

int window_city_transport_embark_formation(tile2i tile) {
    if (!tile.valid()) {
        return 0;
    }

    int formation_id = formations().batalion_at(tile);
    if (formation_id <= 0) {
        formation_id = formations().batalion_at_building(tile.grid_offset());
    }
    if (formation_id <= 0) {
        return 0;
    }

    formation* fm = formations().get(formation_id);
    return (fm && fm->in_use && fm->own_batalion && !fm->in_distant_battle) ? formation_id : 0;
}

city_order_t window_city_transport_order_at(int transport_figure_id, e_transport_pick_mode pick_mode, tile2i tile) {
    figure* f = ::figure_get(transport_figure_id);
    figure_transport_ship* ship
      = (f && f->state == FIGURE_STATE_ALIVE) ? smart_cast<figure_transport_ship>(f) : nullptr;
    if (!ship || !tile.valid()) {
        return {};
    }

    switch (pick_mode) {
    case TRANSPORT_PICK_FORMATION: {
        const int formation_id = window_city_transport_embark_formation(tile);
        const bool boards = formation_id > 0 && ship->can_embark() && formations().get(formation_id)->num_figures > 0;
        return boards ? city_order_t{CITY_ORDER_EMBARK, formation_id, tile} : city_order_t{};
    }
    case TRANSPORT_PICK_LANDING: {
        // map_water_is_point_inside() is bounds-only; require real navigable water.
        auto is_nav_water = [](tile2i t) {
            return t.valid() && map_terrain_is(t, TERRAIN_WATER | TERRAIN_DEEPWATER)
                   && !map_terrain_is(t, TERRAIN_BUILDING);
        };

        tile2i land_order = tile2i::invalid;
        tile2i water = tile;
        if (!is_nav_water(water)) {
            land_order = tile;
            static const vec2i dirs[] = {{0, 1}, {1, 1}, {1, 0}, {1, -1}, {0, -1}, {-1, -1}, {-1, 0}, {-1, 1}};
            auto has_shore = [](tile2i water_tile) {
                for (const vec2i& d : dirs) {
                    tile2i land = water_tile.shifted(d);
                    if (!land.valid()) {
                        continue;
                    }
                    if (map_terrain_is(land, TERRAIN_WATER | TERRAIN_DEEPWATER)) {
                        continue;
                    }
                    if (map_terrain_is(land, TERRAIN_BUILDING | TERRAIN_WALL | TERRAIN_ROCK | TERRAIN_ELEVATION)) {
                        continue;
                    }
                    return true;
                }
                return false;
            };
            water = tile2i::invalid;
            tile2i fallback = tile2i::invalid;
            for (const vec2i& dir : dirs) {
                tile2i cand = tile.shifted(dir);
                if (!is_nav_water(cand)) {
                    continue;
                }
                if (!fallback.valid()) {
                    fallback = cand;
                }
                if (has_shore(cand)) {
                    water = cand;
                    break;
                }
            }
            if (!water.valid()) {
                water = fallback;
            }
        }
        const bool lands = ship->has_troops() && water.valid() && land_order.valid();
        return lands ? city_order_t{CITY_ORDER_LAND, 0, water, land_order} : city_order_t{};
    }
    case TRANSPORT_PICK_MOVE:
    default: {
        int bid = map_building_at(tile);
        if (bid > 0) {
            building* b = ::building_get(bid);
            if (b && b->is_valid()) {
                building_wharf* wharf = building_wharf::of_type(b, BUILDING_TRANSPORT_WHARF);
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
    }
}

bool window_city_transport_click(int transport_figure_id, e_transport_pick_mode pick_mode, tile2i tile) {
    const city_order_t order = window_city_transport_order_at(transport_figure_id, pick_mode, tile);
    switch (order.kind) {
    case CITY_ORDER_EMBARK:
        events::emit(event_player_transport_embark{transport_figure_id, order.target_id});
        break;
    case CITY_ORDER_LAND:
        events::emit(event_player_transport_sail_to_landing{transport_figure_id, order.tile, order.shore});
        break;
    case CITY_ORDER_MOOR:
        events::emit(event_player_transport_move_to_wharf{transport_figure_id, order.target_id, order.tile});
        break;
    case CITY_ORDER_SAIL:
        events::emit(event_player_transport_move_to_tile{transport_figure_id, order.tile});
        break;
    default:
        break;
    }
    return true;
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
        events::emit(event_player_transport_hold{figure_id});
        window_city_mode_show({CITY_MODE_TRANSPORT, figure_id, TRANSPORT_PICK_MOVE});
        break;
    case HOTKEY_TRANSPORT_EVADE:
        events::emit(event_player_transport_evade{figure_id});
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
        events::emit(event_player_transport_repair{figure_id});
        window_city_mode_show({CITY_MODE_TRANSPORT, figure_id, TRANSPORT_PICK_MOVE});
        break;
    case HOTKEY_TRANSPORT_RETURN:
        events::emit(event_player_transport_return{figure_id});
        window_city_show();
        break;
    default:
        break;
    }
}

void __window_city_transport_show(int transport_figure_id, int mode) {
    window_city_mode_show({CITY_MODE_TRANSPORT, transport_figure_id, (e_transport_pick_mode)mode});
}
ANK_FUNCTION(__window_city_transport_show)

int window_city_transport_at(tile2i tile) {
    int figure_id = map_figure_id_get(tile);
    while (figure_id > 0) {
        figure* f = ::figure_get(figure_id);
        if (f->state == FIGURE_STATE_ALIVE && smart_cast<figure_transport_ship>(f)) {
            return figure_id;
        }
        figure_id = (figure_id != f->next_figure) ? f->next_figure : 0;
    }
    return 0;
}
