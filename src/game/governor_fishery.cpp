#include "game/governor_fishery.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_resource.h"
#include "core/calc.h"
#include "figure/figure.h"
#include "game/game_config.h"
#include "game/governor_ground.h"
#include "grid/grid.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "grid/water.h"
#include "scenario/scenario.h"

#include <algorithm>

bool governor_fishery_t::lacks_shipwright() {
    return !game_features::gameplay_fishing_wharf_spawn_boats
           && !city_building_stats().count_total(BUILDING_SHIPWRIGHT);
}

bool governor_fishery_t::short_of_food(int months) {
    const auto& resources = city_resource();
    return !scenario().kingdom_supplies_grain && resources.food_needed_per_month > 0
           && resources.food_supply_months < months;
}

int governor_fishery_t::wharves_wanted() const {
    const int yield = std::max(1, _rules.wharf_catch);
    return (city_resource().food_needed_per_month + yield - 1) / yield;
}

bool governor_fishery_t::room_for_wharf() const {
    int wharves = 0;
    int waiting = 0;
    buildings_valid_do(
      [&](building& b) {
          wharves += b.is_main();
          waiting += b.is_main() && (!b.num_workers || !b.get_figure(BUILDING_SLOT_BOAT)->is_valid());
      },
      BUILDING_FISHING_WHARF);
    return !waiting && wharves < wharves_wanted();
}

bool governor_fishery_t::wharf_without_boat() {
    bool found = false;
    buildings_valid_do(
      [&](building& b) { found = found || (b.is_main() && !b.get_figure(BUILDING_SLOT_BOAT)->is_valid()); },
      BUILDING_FISHING_WHARF);
    return found;
}

bool governor_fishery_t::wanted() const {
    return city_resource().is_food_allowed(RESOURCE_FISH) && scenario().building_allowed(BUILDING_FISHING_WHARF)
           && (!lacks_shipwright() || scenario().building_allowed(BUILDING_SHIPWRIGHT)) && short_of_food(_rules.months)
           && (room_for_wharf() || (lacks_shipwright() && wharf_without_boat()));
}

governor_fishery_t::site_t governor_fishery_t::next_site(tile2i granary, const road_length_t& road_length) const {
    const bool boat_first = lacks_shipwright() && wharf_without_boat();
    const tile2i wharf = boat_first ? tile2i::invalid : site(BUILDING_FISHING_WHARF, granary, road_length);
    if (!boat_first && (!wharf.valid() || !lacks_shipwright())) {
        return {BUILDING_FISHING_WHARF, wharf};
    }
    const int wharf_size = building_static_params::get(BUILDING_FISHING_WHARF).building_size;
    const int yard_size = building_static_params::get(BUILDING_SHIPWRIGHT).building_size;
    const tile2i yard = site(BUILDING_SHIPWRIGHT, granary, [&](e_building_type type, tile2i tile) {
        const bool overlaps = wharf.valid() && tile.x() < wharf.x() + wharf_size && wharf.x() < tile.x() + yard_size
                              && tile.y() < wharf.y() + wharf_size && wharf.y() < tile.y() + yard_size;
        return overlaps ? NO_ROAD : road_length(type, tile);
    });
    return {BUILDING_SHIPWRIGHT, yard};
}

tile2i governor_fishery_t::nearest_point(tile2i tile) {
    tile2i nearest = tile2i::invalid;
    for (const tile2i& point : scenario().fishing_points) {
        if (point.x() > 0
            && (!nearest.valid() || calc_maximum_distance(tile, point) < calc_maximum_distance(tile, nearest))) {
            nearest = point;
        }
    }
    return nearest;
}

int governor_fishery_t::wharves_at(tile2i point) {
    int wharves = 0;
    buildings_valid_do([&](building& b) { wharves += b.is_main() && nearest_point(b.tile) == point; },
      BUILDING_FISHING_WHARF);
    return wharves;
}

bool governor_fishery_t::shore(tile2i tile, int size) {
    for (int i = 0; i < size * size; ++i) {
        const tile2i part(tile.x() + i % size, tile.y() + i / size);
        if (!governor_ground_t::inside(part)
            || map_terrain_is(part, (TERRAIN_NOT_CLEAR | TERRAIN_FLOODPLAIN) & ~TERRAIN_WATER)) {
            return false;
        }
    }
    return map_shore_determine_orientation(tile, size, false).match;
}

tile2i governor_fishery_t::site(e_building_type type, tile2i granary, const road_length_t& road_length) const {
    const int size = building_static_params::get(type).building_size;
    tile2i best = tile2i::invalid;
    int best_cost = 0;
    for (const tile2i& point : scenario().fishing_points) {
        if (point.x() <= 0 || (type == BUILDING_FISHING_WHARF && wharves_at(point) >= _rules.wharves_per_point)) {
            continue;
        }
        routing().calculate_distances_water_boat(point);
        for (int y = 0; y < map_grid_height(); ++y) {
            for (int x = 0; x < map_grid_width(); ++x) {
                const tile2i tile(x, y);
                tile2i water;
                if (!shore(tile, size) || nearest_point(tile) != point || !map_water_tile_next_to(tile, size, water)) {
                    continue;
                }
                const int sail = routing().distance(water);
                const int road = sail > 0 && sail <= _rules.boat_range ? road_length(type, tile) : NO_ROAD;
                const int cost = sail + road + calc_maximum_distance(tile, granary);
                if (road != NO_ROAD && (!best.valid() || cost < best_cost)) {
                    best = tile;
                    best_cost = cost;
                }
            }
        }
    }
    return best;
}
