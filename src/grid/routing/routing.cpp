#include "routing.h"

#include "building/building_dike.h"
#include "city/city_animals.h"
#include "grid/vegetation.h"
#include "core/profiler.h"
#include "grid/building.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "grid/road_canal.h"
#include "grid/terrain.h"
#include "grid/bridge.h"
#include "grid/water.h"
#include "routing_grids.h"
#include "core/config_registry.h"

const e_routed_mode_tokens_t ANK_CONFIG_ENUM(e_routed_mode_tokens);

#include <cmath>

routing_t& routing() {
    static routing_t instance;
    return instance;
}

static bool can_place_on_crossing_no_neighboring(int grid_offset, int terrain_underneath, int terrain_to_avoid, int d_x, int d_y, bool adjacent) {
    // this is similar to the way Pharaoh does it... it only allows to build in alternating rows/columns
    // after starting the road placement. not perfect, but it works.
    d_x++;
    d_y++;
    if (adjacent) {
        if (map_terrain_has_adjacent_y_with_type(grid_offset, terrain_underneath)) {
            if (map_terrain_has_adjacent_x_with_type(grid_offset, terrain_to_avoid))
                return false;

            if (d_x % 2 == 0)
                return false;
        }

        if (map_terrain_has_adjacent_x_with_type(grid_offset, terrain_underneath)) {
            if (map_terrain_has_adjacent_y_with_type(grid_offset, terrain_to_avoid))
                return false;

            if (d_y % 2 == 0)
                return false;
        }
    } else {
        if (!map_terrain_is(grid_offset, terrain_underneath))
            return true;

        if (map_terrain_has_adjacent_x_with_type(grid_offset, terrain_underneath)) {
            if (map_terrain_has_adjacent_x_with_type(grid_offset, terrain_to_avoid))
                return false;

            if (d_x % 2 == 0)
                return false;
        }

        if (map_terrain_has_adjacent_y_with_type(grid_offset, terrain_underneath)) {
            if (map_terrain_has_adjacent_y_with_type(grid_offset, terrain_to_avoid))
                return false;
            if (d_y % 2 == 0)
                return false;
        }
    }
    return true;
}

static void callback_calc_distance(routing_queue_t& q, int next_offset, int dist) {
    OZZY_PROFILER_FUNCTION();
    if (grids().get(e_grid_id::routing_land_citizen).get(next_offset) >= CITIZEN_0_ROAD)
        q.enqueue(next_offset, dist);
}

void routing_t::clear_stats() {
    stats = {};
}

void routing_t::calculate_distances(tile2i tile) {
    ++stats.total_routes_calculated;
    queue.route(tile.grid_offset(), -1, callback_calc_distance);
}

static void callback_calc_distance_water_boat(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_tiles_water).get(next_offset) != WATER_N1_BLOCKED
        && grids().get(e_grid_id::routing_tiles_water).get(next_offset) != WATER_N3_LOW_BRIDGE) {
        q.enqueue(next_offset, dist);
        if (grids().get(e_grid_id::routing_tiles_water).get(next_offset) == WATER_N2_MAP_EDGE) {
            int v = grids().get(e_grid_id::routing_distance).get(next_offset);
            //            safe_i16(grids().get(e_grid_id::routing_distance))->items[next_offset] += 4;
            grids().get(e_grid_id::routing_distance).set(next_offset, v + 4);
        }
    }
}

void routing_t::calculate_distances_water_boat(tile2i tile) {
    assert(tile.valid());
    int grid_offset = tile.grid_offset();
    if (grids().get(e_grid_id::routing_tiles_water).get(grid_offset) == WATER_N1_BLOCKED) {
        queue.clear_distances();
    } else {
        queue.route_boat(grid_offset, callback_calc_distance_water_boat);
    }
}

static void callback_calc_distance_deepwater(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_tiles_water).get(next_offset) != WATER_N1_BLOCKED) {
        if (map_terrain_is(next_offset, TERRAIN_DEEPWATER)) {
            q.enqueue(next_offset, dist);
        }
    }
}
void routing_t::calculate_distances_deepwater(tile2i tile) {
    int grid_offset = tile.grid_offset();
    if (grids().get(e_grid_id::routing_tiles_water).get(grid_offset) == WATER_N1_BLOCKED) {
        queue.clear_distances();
    } else {
        queue.route_dir8(grid_offset, callback_calc_distance_deepwater);
    }
}
static void callback_calc_distance_build_wall(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_land_citizen).get(next_offset) == CITIZEN_4_CLEAR_TERRAIN) {
        q.enqueue(next_offset, dist);
    }
}

static void callback_calc_distance_build_dike(routing_queue_t& q, int next_offset, int dist) {
    tile2i tile(next_offset);
    if (!building_dike::can_place_on_tile(tile)) {
        return;
    }
    q.enqueue(next_offset, dist);
}
static void callback_calc_distance_build_road(routing_queue_t& q, int next_offset, int dist) {
    bool blocked = false;
    int d_x = MAP_X(next_offset) - MAP_X(q.get(0));
    int d_y = MAP_Y(next_offset) - MAP_Y(q.get(0));
    switch (grids().get(e_grid_id::routing_land_citizen).get(next_offset)) {
    case CITIZEN_N3_CANAL:
        if (!map_can_place_road_under_canal(tile2i(next_offset)))
            blocked = true;
        if (!can_place_on_crossing_no_neighboring(next_offset, TERRAIN_CANAL, TERRAIN_ROAD, d_x, d_y, false))
            blocked = true;
        break;

    case CITIZEN_2_PASSABLE_TERRAIN: // rubble, garden, access ramp
    case CITIZEN_N1_BLOCKED:         // non-empty land
        if (map_terrain_is(next_offset, TERRAIN_DIKE)) {
            // Allow road on dike (sluice) — both floodplain and edge dikes.
            break;
        }
        if (!map_terrain_is(next_offset, TERRAIN_FLOODPLAIN) || map_terrain_is(next_offset, TERRAIN_WATER)
            || map_terrain_is(next_offset, TERRAIN_BUILDING))
            blocked = true;
        break;

    default:
        if (!map_terrain_is(next_offset, TERRAIN_FLOODPLAIN)
            && map_terrain_has_adjecent_with_type(next_offset, TERRAIN_FLOODPLAIN)) { // on the EDGE of floodplains
            if (map_terrain_count_directly_adjacent_with_type(next_offset, TERRAIN_FLOODPLAIN) != 1)
                blocked = true;
            else if (!can_place_on_crossing_no_neighboring(
                       next_offset, TERRAIN_FLOODPLAIN, TERRAIN_ROAD, d_x, d_y, true))
                blocked = true;
        }
        break;
    }
    if (!blocked)
        q.enqueue(next_offset, dist);
}

static void callback_calc_distance_build_aqueduct(routing_queue_t& q, int next_offset, int dist) {
    bool blocked = false;
    int d_x = MAP_X(next_offset) - MAP_X(q.get(0));
    int d_y = MAP_Y(next_offset) - MAP_Y(q.get(0));
    switch (grids().get(e_grid_id::routing_land_citizen).get(next_offset)) {
    case CITIZEN_0_ROAD: // rubble, garden, access ramp
        if (!map_can_place_canal_on_road(tile2i(next_offset)))
            blocked = true;
        if (!can_place_on_crossing_no_neighboring(next_offset, TERRAIN_ROAD, TERRAIN_CANAL, d_x, d_y, false))
            blocked = true;
        break;

    case CITIZEN_2_PASSABLE_TERRAIN: // rubble, garden, access ramp
    case CITIZEN_N1_BLOCKED:         // non-empty land
        // Dikes are embankments — canals must not share the tile (plan: no canal|dike).
        if (map_terrain_is(next_offset, TERRAIN_DIKE)) {
            blocked = true;
            break;
        }
        if (!map_terrain_is(next_offset, TERRAIN_FLOODPLAIN) || map_terrain_is(next_offset, TERRAIN_WATER)
            || map_terrain_is(next_offset, TERRAIN_BUILDING))
            blocked = true;
        break;

    default:
        if (!map_terrain_is(next_offset, TERRAIN_FLOODPLAIN)
            && map_terrain_has_adjecent_with_type(next_offset, TERRAIN_FLOODPLAIN)) { // on the EDGE of floodplains
            blocked = true; // CAN NOT place canals on floodplain edges directly in Pharaoh
        }
        break;
    }
    if (!blocked)
        q.enqueue(next_offset, dist);
}

bool routing_t::can_place_initial_road_or_canal(int grid_offset, int is_canal) const {
    switch (grids().get(e_grid_id::routing_land_citizen).get(grid_offset)) {
    case CITIZEN_N1_BLOCKED:
        // Road may start on a dike (sluice). Canal may not.
        if (map_terrain_is(grid_offset, TERRAIN_DIKE)) {
            if (is_canal) {
                return false;
            }
            break;
        }
        // not open land, can only if floodplain (not underwater)
        if (!map_terrain_is(grid_offset, TERRAIN_FLOODPLAIN) || map_terrain_is(grid_offset, TERRAIN_WATER)) {
            return false;
        }
        break;

    case CITIZEN_2_PASSABLE_TERRAIN:
        if (!map_terrain_is(grid_offset, TERRAIN_FLOODPLAIN) || map_terrain_is(grid_offset, TERRAIN_WATER)) {
            return false;
        }
        break;

    case CITIZEN_0_ROAD:
        if (is_canal) {
            if (!map_can_place_canal_on_road(tile2i(grid_offset)))
                return false;

            if (!can_place_on_crossing_no_neighboring(grid_offset, TERRAIN_ROAD, TERRAIN_CANAL, 0, 0, false))
                return false;
        }
        break;

    case CITIZEN_N3_CANAL:
        if (!is_canal) {
            if (!map_can_place_road_under_canal(tile2i(grid_offset)))
                return false;
            if (!can_place_on_crossing_no_neighboring(grid_offset, TERRAIN_CANAL, TERRAIN_ROAD, 0, 0, false))
                return false;
        }
        break;

    default:
        if (!map_terrain_is(grid_offset, TERRAIN_FLOODPLAIN)
            && map_terrain_has_adjecent_with_type(grid_offset, TERRAIN_FLOODPLAIN)) { // on the EDGE of floodplains
            if (map_terrain_count_directly_adjacent_with_type(grid_offset, TERRAIN_FLOODPLAIN)
                != 1) // floodplain CORNER
                return false;
            else { // floodplain EDGES
                if (is_canal)
                    return false; // CAN NOT place canals on floodplain edges directly in Pharaoh
                else if (!can_place_on_crossing_no_neighboring(grid_offset, TERRAIN_FLOODPLAIN, TERRAIN_ROAD, 0, 0, true))
                    return false;
            }
        }
        break;
    }

    // herd spawn points
    if (city_animals().breeding_ground_at(tile2i(grid_offset), 1)) {
        return false;
    }
    return true;
}

bool routing_t::calculate_distances_for_building(e_routed_mode type, tile2i tile) {
    queue.clear_distances();
    int source_offset = tile.grid_offset();

    switch (type) {
    case ROUTED_BUILDING_ROAD:
        if (!can_place_initial_road_or_canal(source_offset, false))
            return false;

        if (map_terrain_is(source_offset, TERRAIN_CANAL) && !map_can_place_road_under_canal(tile))
            return false;

        queue.route(source_offset, -1, callback_calc_distance_build_road);
        break;

    case ROUTED_BUILDING_CANALS:
        if (!can_place_initial_road_or_canal(source_offset, true))
            return false;

        if (map_terrain_is(source_offset, TERRAIN_ROAD) && !map_can_place_canal_on_road(tile))
            return false;

        queue.route(source_offset, -1, callback_calc_distance_build_aqueduct);
        break;

    case ROUTED_BUILDING_WALL:
        queue.route(tile.grid_offset(), -1, callback_calc_distance_build_wall);
        break;

    case ROUTED_BUILDING_DIKE:
        queue.route(tile.grid_offset(), -1, callback_calc_distance_build_dike);
        break;

    default:
        assert(false);
    }
    ++stats.total_routes_calculated;
    return true;
}

static bool callback_delete_wall_canal(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_land_citizen).get(next_offset) < CITIZEN_0_ROAD) {
        if (map_terrain_is(next_offset, TERRAIN_CANAL | TERRAIN_WALL)) {
            map_terrain_remove(next_offset, TERRAIN_CLEARABLE);
            return true;
        }
    } else {
        q.enqueue(next_offset, dist);
    }
    return false;
}

void routing_t::delete_first_wall_or_aqueduct(int x, int y) {
    ++stats.total_routes_calculated;
    queue.route_until(MAP_OFFSET(x, y), callback_delete_wall_canal);
}

bool figure::is_fighting_friendly() {
    return is_friendly() && in_attack();
}

bool figure::is_fighting_enemy() {
    return !is_friendly() && in_attack();
}

static int has_fighting_friendly(int grid_offset) {
    return map_figure_foreach_until(grid_offset, TEST_SEARCH_FIGHTING_FRIENDLY);
}

static int has_fighting_enemy(int grid_offset) {
    return map_figure_foreach_until(grid_offset, TEST_SEARCH_FIGHTING_ENEMY);
}

bool routing_t::citizen_found_terrain(tile2i src, tile2i* dst, int terrain_type) {
    auto callback_travel_found_terrain = [terrain_type](routing_queue_t& q, int next_offset, int dist) {
        if (grids().get(e_grid_id::routing_land_citizen).get(next_offset) >= CITIZEN_0_ROAD
            && !has_fighting_friendly(next_offset)) {
            q.enqueue(next_offset, dist);
            if (map_terrain_is(next_offset, terrain_type)) {
                return true;
            }
        }
        return false;
    };

    int src_offset = src.grid_offset();
    ++stats.total_routes_calculated;
    tile2i found_tile;
    const bool found = queue.route_until_found(src_offset, found_tile, callback_travel_found_terrain);
    if (dst != nullptr) {
        *dst = found_tile;
    }
    return found;
}

resource_tile routing_t::citizen_found_reeds(tile2i src) {
    auto callback_travel_found_reeds = [](routing_queue_t& q, int next_offset, int dist) {
        if (grids().get(e_grid_id::routing_land_citizen).get(next_offset) >= CITIZEN_0_ROAD
            && !has_fighting_friendly(next_offset)) {
            q.enqueue(next_offset, dist);
            if (map_terrain_is(next_offset, TERRAIN_MARSHLAND)) {
                // requires tile to be fully within a 3x3 marshland area
                if (map_terrain_all_tiles_in_radius_are(tile2i(next_offset), 1, 1, TERRAIN_MARSHLAND)) {
                    if (can_harvest_point(next_offset))
                        return true;
                }
            }
        }
        return false;
    };

    int src_offset = src.grid_offset();
    ++stats.total_routes_calculated;
    tile2i dst;
    const bool found = queue.route_until_found(src_offset, dst, callback_travel_found_reeds);

    return { found ? RESOURCE_REEDS : RESOURCE_NONE, dst };
}

resource_tile routing_t::citizen_found_timber(tile2i src) {
    auto callback_travel_found_timber = [](routing_queue_t& q, int next_offset, int dist) {
        if ((grids().get(e_grid_id::routing_land_citizen).get(next_offset) >= CITIZEN_0_ROAD
              || map_terrain_is(next_offset, TERRAIN_TREE))
            && !has_fighting_friendly(next_offset)) {
            q.enqueue(next_offset, dist);
            if (map_terrain_is(next_offset, TERRAIN_TREE)) {
                if (can_harvest_point(next_offset))
                    return true;
            }
        }
        return false;
    };

    int src_offset = src.grid_offset();
    ++stats.total_routes_calculated;
    tile2i dst;
    const bool found = queue.route_until_found(src_offset, dst, callback_travel_found_timber);
    return { found ? RESOURCE_TIMBER : RESOURCE_NONE, dst };
}

template <typename F>
int routing_t::find_first_of(tile2i src, const int* offsets, int count, F&& can_enter) {
    auto index_of = [offsets, count](int offset) {
        for (int i = 0; i < count; i++) {
            if (offsets[i] == offset) {
                return i + 1;
            }
        }
        return 0;
    };

    ++stats.total_routes_calculated;
    const int at_source = index_of(src.grid_offset());
    if (at_source > 0) {
        return at_source;
    }

    int found = 0;
    auto callback_travel_first_of = [&found, &index_of, &can_enter](routing_queue_t& q, int next_offset, int dist) {
        if (can_enter(next_offset)) {
            q.enqueue(next_offset, dist);
            found = index_of(next_offset);
            return found > 0;
        }
        return false;
    };

    tile2i dst;
    queue.route_until_found(src.grid_offset(), dst, callback_travel_first_of);
    return found;
}

int routing_t::citizen_find_first_of_any(tile2i src, const int* offsets, int count) {
    return find_first_of(src, offsets, count, [](int grid_offset) {
        return grids().get(e_grid_id::routing_land_citizen).get(grid_offset) >= CITIZEN_0_ROAD
               && !has_fighting_friendly(grid_offset);
    });
}

int routing_t::citizen_find_first_of_road(tile2i src, const int* offsets, int count, bool allow_ferry) {
    return find_first_of(src, offsets, count, [allow_ferry](int grid_offset) {
        const int land = grids().get(e_grid_id::routing_land_citizen).get(grid_offset);
        return land >= CITIZEN_0_ROAD && land < CITIZEN_2_PASSABLE_TERRAIN
               && (allow_ferry || !map_terrain_is(grid_offset, TERRAIN_FERRY_ROUTE));
    });
}

bool routing_t::citizen_land_enterable(int grid_offset, bool allow_ferry) {
    const bool ferry_route = map_terrain_is(grid_offset, TERRAIN_FERRY_ROUTE);
    if (ferry_route && !allow_ferry) {
        return false;
    }
    return grids().get(e_grid_id::routing_land_citizen).get(grid_offset) >= CITIZEN_0_ROAD
           && !has_fighting_friendly(grid_offset)
           && (!map_terrain_is(grid_offset, TERRAIN_WATER) || ferry_route || map_is_bridge(grid_offset));
}

int routing_t::citizen_find_first_of_land(tile2i src, const int* offsets, int count, bool allow_ferry) {
    return find_first_of(src, offsets, count,
      [allow_ferry](int grid_offset) { return citizen_land_enterable(grid_offset, allow_ferry); });
}

static void callback_travel_citizen_land(routing_queue_t& q, int next_offset, int dist) {
    if (routing_t::citizen_land_enterable(next_offset, false)) {
        q.enqueue(next_offset, dist);
    }
}

static void callback_travel_citizen_land_ferry(routing_queue_t& q, int next_offset, int dist) {
    if (routing_t::citizen_land_enterable(next_offset, true)) {
        q.enqueue(next_offset, dist);
    }
}

bool routing_t::citizen_can_travel_over_land(tile2i src, tile2i dst, bool allow_ferry) {
    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();
    ++stats.total_routes_calculated;
    queue.route(src_offset, dst_offset,
      allow_ferry ? callback_travel_citizen_land_ferry : callback_travel_citizen_land);
    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

static void callback_travel_citizen_road(routing_queue_t& q, int next_offset, int dist) {
    if (map_terrain_is(next_offset, TERRAIN_FERRY_ROUTE)) {
        return;
    }
    if (grids().get(e_grid_id::routing_land_citizen).get(next_offset) >= CITIZEN_0_ROAD
        && grids().get(e_grid_id::routing_land_citizen).get(next_offset) < CITIZEN_2_PASSABLE_TERRAIN) {
        q.enqueue(next_offset, dist);
    }
}

static void callback_travel_citizen_road_ferry(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_land_citizen).get(next_offset) >= CITIZEN_0_ROAD
        && grids().get(e_grid_id::routing_land_citizen).get(next_offset) < CITIZEN_2_PASSABLE_TERRAIN) {
        q.enqueue(next_offset, dist);
    }
}

bool routing_t::citizen_can_travel_over_road(tile2i src, tile2i dst, bool allow_ferry) {
    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();
    ++stats.total_routes_calculated;
    queue.route(src_offset, dst_offset,
      allow_ferry ? callback_travel_citizen_road_ferry : callback_travel_citizen_road);
    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

static void callback_travel_citizen_road_garden(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_land_citizen).get(next_offset) >= CITIZEN_0_ROAD
        && grids().get(e_grid_id::routing_land_citizen).get(next_offset) <= CITIZEN_2_PASSABLE_TERRAIN) {
        q.enqueue(next_offset, dist);
    }
}

bool routing_t::citizen_can_travel_over_road_garden(int src_x, int src_y, int dst_x, int dst_y) {
    int src_offset = MAP_OFFSET(src_x, src_y);
    int dst_offset = MAP_OFFSET(dst_x, dst_y);
    ++stats.total_routes_calculated;
    queue.route(src_offset, dst_offset, callback_travel_citizen_road_garden);
    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

bool routing_t::animal_can_travel(tile2i src, tile2i dst) {
    auto callback_travel_animal = [this](routing_queue_t& q, int next_offset, int dist) {
        if (has_fighting_enemy(next_offset)) {
            return;
        }
        if (animal_passable(next_offset)) {
            q.enqueue(next_offset, dist);
        }
    };

    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();
    ++stats.total_routes_calculated;
    queue.route(src_offset, dst_offset, callback_travel_animal);
    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}
static void callback_travel_anywhere(routing_queue_t& q, int next_offset, int dist) {
    q.enqueue(next_offset, dist);
}

bool routing_t::can_travel_anywhere(tile2i src, tile2i dst) {
    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();
    ++stats.total_routes_calculated;
    queue.route(src_offset, dst_offset, callback_travel_anywhere);
    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

static void callback_travel_walls(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_tiles_walls).get(next_offset) >= WALL_0_PASSABLE
        && grids().get(e_grid_id::routing_tiles_walls).get(next_offset) <= 2) {
        q.enqueue(next_offset, dist);
    }
}

bool routing_t::can_travel_over_walls(int src_x, int src_y, int dst_x, int dst_y) {
    int src_offset = MAP_OFFSET(src_x, src_y);
    int dst_offset = MAP_OFFSET(dst_x, dst_y);
    ++stats.total_routes_calculated;
    queue.route(src_offset, dst_offset, callback_travel_walls);
    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

static void callback_travel_noncitizen_land_through_building(routing_queue_t& q, int next_offset, int dist,
  int through_building_id) {
    if (has_fighting_enemy(next_offset)) {
        return;
    }

    if (grids().get(e_grid_id::routing_land_noncitizen).get(next_offset) == NONCITIZEN_0_PASSABLE) {
        return q.enqueue(next_offset, dist);
    }

    if (grids().get(e_grid_id::routing_land_noncitizen).get(next_offset) == NONCITIZEN_2_CLEARABLE) {
        return q.enqueue(next_offset, dist);
    }

    if (through_building_id > 0 && map_building_at(next_offset) == through_building_id) {
        return q.enqueue(next_offset, dist);
    }
}

static void callback_travel_noncitizen_land(routing_queue_t& q, int next_offset, int dist) {
    if (has_fighting_enemy(next_offset)) {
        return;
    }

    const int32_t pas = grids().get(e_grid_id::routing_land_noncitizen).get(next_offset);
    if (pas >= NONCITIZEN_0_PASSABLE && pas < NONCITIZEN_5_FORT) {
        q.enqueue(next_offset, dist);
    }
}

bool routing_t::amphibia_can_travel_over_land_water(tile2i src, tile2i dst, int only_through_building_id,
  int max_tiles) {
    auto callback_travel_amphibia_land_water_through_building
      = [only_through_building_id](routing_queue_t& q, int next_offset, int dist) {
            if (has_fighting_enemy(next_offset)) {
                return;
            }

            const int32_t pas = grids().get(e_grid_id::routing_land_amphibia).get(next_offset);
            if (grids().get(e_grid_id::routing_land_amphibia).get(next_offset) == AMPHIBIA_0_PASSABLE) {
                return q.enqueue(next_offset, dist);
            }

            if (only_through_building_id > 0
                && grids().get(e_grid_id::routing_land_amphibia).get(next_offset) == AMPHIBIA_1_BUILDING
                && map_building_at(next_offset) == only_through_building_id) {
                return q.enqueue(next_offset, dist);
            }
        };

    auto amphibia_can_enter = [this](int offset) {
        if (has_fighting_enemy(offset)) {
            return false;
        }

        const int32_t pas = grids().get(e_grid_id::routing_land_amphibia).get(offset);
        return pas == AMPHIBIA_0_PASSABLE
               || (pas == AMPHIBIA_1_BUILDING && tile_check(TERRAIN_USAGE_AMPHIBIA, offset) >= 0);
    };

    auto callback_travel_amphibia_land_water = [&amphibia_can_enter](routing_queue_t& q, int next_offset, int dist) {
        if (amphibia_can_enter(next_offset)) {
            q.enqueue(next_offset, dist);
        }
    };

    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();

    if (only_through_building_id <= 0 && src_offset != dst_offset && !amphibia_can_enter(dst_offset)) {
        return false;
    }

    ++stats.total_routes_calculated;
    ++stats.enemy_routes_calculated;

    if (only_through_building_id > 0) {
        queue.route(src_offset, dst_offset, callback_travel_amphibia_land_water_through_building);
    } else {
        queue.route_max(src_offset, dst_offset, max_tiles, callback_travel_amphibia_land_water);
    }

    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

bool routing_t::enemy_can_travel_over_land(tile2i src, tile2i dst, int only_through_building_id, int max_tiles) {
    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();

    ++stats.total_routes_calculated;
    ++stats.enemy_routes_calculated;

    if (only_through_building_id > 0) {
        queue.route(src_offset, dst_offset, [only_through_building_id](routing_queue_t& q, int next_offset, int dist) {
            callback_travel_noncitizen_land_through_building(q, next_offset, dist, only_through_building_id);
        });
    } else {
        queue.route_max(src_offset, dst_offset, max_tiles, callback_travel_noncitizen_land);
    }

    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

static void callback_travel_enemy_through_everything(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_land_noncitizen).get(next_offset) >= NONCITIZEN_0_PASSABLE)
        q.enqueue(next_offset, dist);
}

bool routing_t::enemy_can_travel_through_everything(tile2i src, tile2i dst) {
    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();

    ++stats.total_routes_calculated;
    ++stats.enemy_routes_calculated;

    queue.route(src_offset, dst_offset, callback_travel_enemy_through_everything);
    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

bool routing_t::noncitizen_can_travel_over_land(tile2i src, tile2i dst, int only_through_building_id, int max_tiles) {
    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();

    ++stats.total_routes_calculated;
    ++stats.noncitizen_routes_calculated;

    if (only_through_building_id > 0) {
        queue.route(src_offset, dst_offset, [only_through_building_id](routing_queue_t& q, int next_offset, int dist) {
            callback_travel_noncitizen_land_through_building(q, next_offset, dist, only_through_building_id);
        });
    } else {
        queue.route_max(src_offset, dst_offset, max_tiles, callback_travel_noncitizen_land);
    }

    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

static void callback_travel_noncitizen_through_everything(routing_queue_t& q, int next_offset, int dist) {
    if (grids().get(e_grid_id::routing_land_noncitizen).get(next_offset) >= NONCITIZEN_0_PASSABLE)
        q.enqueue(next_offset, dist);
}

bool routing_t::noncitizen_can_travel_through_everything(tile2i src, tile2i dst) {
    int src_offset = src.grid_offset();
    int dst_offset = dst.grid_offset();
    ++stats.total_routes_calculated;
    queue.route(src_offset, dst_offset, callback_travel_noncitizen_through_everything);
    return grids().get(e_grid_id::routing_distance).get(dst_offset) != 0;
}

int routing_t::distance(int grid_offset) const {
    return grids().get(e_grid_id::routing_distance).get(grid_offset);
}
