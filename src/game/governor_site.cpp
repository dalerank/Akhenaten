#include "game/governor_site.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_migration.h"
#include "city/city_population.h"
#include "city/city_resource.h"
#include "core/calc.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

#include <algorithm>

static constexpr int NEW_HOUSE_PEOPLE = 5;

bool governor_site_t::clear(tile2i tile) {
    return !map_terrain_is(tile, TERRAIN_NOT_CLEAR | TERRAIN_FLOODPLAIN);
}

int governor_site_t::population_target() const {
    const auto& goal = scenario().win_criteria.population;
    if (goal.enabled && goal.goal > 0) {
        return goal.goal;
    }
    const int limit = city_migration().population_limit();
    return limit > 0 ? limit : _rules.housing_population;
}

bool governor_site_t::wants_housing() const {
    const auto& population = city_population();
    return _rules.housing_room > 0 && population.current + population.room_in_houses < population_target()
           && population.room_in_houses < _rules.housing_room && scenario().building_allowed(BUILDING_HOUSE_VACANT_LOT);
}

bool governor_site_t::wants_granary() const {
    return _rules.food_months > 0 && city_population().current > 0 && scenario().building_allowed(BUILDING_GRANARY)
           && !city_building_stats().count_total(BUILDING_GRANARY);
}

bool governor_site_t::wants_food() const {
    return _rules.food_months > 0 && city_resource().food_supply_months < _rules.food_months
           && city_building_stats().count_total(BUILDING_GRANARY) > 0 && food_staffed();
}

bool governor_site_t::food_staffed() const {
    int producers = 0;
    int idle = 0;
    for (const e_building_type type : _rules.food_sources) {
        buildings_valid_do(
          [&](building& b) {
              producers += b.is_main();
              idle += b.is_main() && !b.num_workers;
          },
          type);
    }
    const int enough = _rules.food_people ? 1 + city_population().current / _rules.food_people : producers + 1;
    return !idle && producers < enough;
}

governor_site_t::frontage_t governor_site_t::frontage(tile2i road) const {
    frontage_t total = {};
    for (int dy = -_rules.housing_radius; dy <= _rules.housing_radius; ++dy) {
        for (int dx = -_rules.housing_radius; dx <= _rules.housing_radius; ++dx) {
            const tile2i tile(road.x() + dx, road.y() + dy);
            if (!map_grid_is_inside(tile, vec2i{1, 1}) || !clear(tile)
                || !map_closest_road_within_radius(tile, 1, HOUSE_ROAD_DISTANCE).valid()) {
                continue;
            }
            ++total.lots;
            total.water += map_terrain_is(tile, TERRAIN_GROUNDWATER) && map_has_road_access(tile, 1);
        }
    }
    return total;
}

bool governor_site_t::grows_here(e_building_type type) {
    return city_resource().is_food_allowed(building_static_params::get(type).output.resource);
}

tile2i governor_site_t::food_tile(e_building_type type, tile2i from) const {
    tile2i best = tile2i::invalid;
    if (type != BUILDING_HUNTING_LODGE) {
        return best;
    }
    for (const herd_point_t& herd : scenario().herd_points_prey) {
        if (herd.valid()
            && (!best.valid() || calc_maximum_distance(from, herd.tile) < calc_maximum_distance(from, best))) {
            best = herd.tile;
        }
    }
    return best;
}

int governor_site_t::food_distance(tile2i road) const {
    int best = -1;
    for (const e_building_type type : _rules.food_sources) {
        const tile2i tile = grows_here(type) ? food_tile(type, road) : tile2i::invalid;
        if (tile.valid() && (best < 0 || calc_maximum_distance(road, tile) < best)) {
            best = calc_maximum_distance(road, tile);
        }
    }
    return best;
}

tile2i governor_site_t::find_center() const {
    const int wanted = population_target() / NEW_HOUSE_PEOPLE;
    tile2i best = tile2i::invalid;
    int best_lots = 0;
    int best_food = 0;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            if (!map_terrain_is(tile, TERRAIN_ROAD)) {
                continue;
            }
            const frontage_t found = frontage(tile);
            const int lots = std::min(found.lots, wanted);
            if (!found.water || lots < best_lots) {
                continue;
            }
            const int distance = food_distance(tile);
            const int food = distance < 0 ? 0 : std::max(distance, _rules.food_gap);
            if (best.valid() && lots == best_lots && food >= best_food) {
                continue;
            }
            best = tile;
            best_lots = lots;
            best_food = food;
        }
    }
    return best;
}

tile2i governor_site_t::step_towards(tile2i from, tile2i to, int distance) {
    const int total = calc_maximum_distance(from, to);
    if (total <= distance) {
        return to;
    }
    return tile2i(from.x() + (to.x() - from.x()) * distance / total, from.y() + (to.y() - from.y()) * distance / total);
}

tile2i governor_site_t::food_site(e_building_type type, tile2i homes) const {
    const tile2i food = scenario().building_allowed(type) ? food_tile(type, homes) : tile2i::invalid;
    return food.valid() ? step_towards(homes, food, _rules.food_reach) : food;
}

tile2i governor_site_t::granary_site(tile2i homes) const {
    for (const e_building_type type : _rules.food_sources) {
        const tile2i food = food_site(type, homes);
        if (food.valid()) {
            return step_towards(homes, food, _rules.food_reach / 2);
        }
    }
    return homes;
}
