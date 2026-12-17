#include "game/governor_town.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_population.h"
#include "grid/floodplain.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

#include <algorithm>

int governor_farming_t::farms() const {
    int count = 0;
    for (const e_building_type type : _rules.farms) {
        count += city_building_stats().count_total(type);
    }
    return count;
}

e_building_type governor_farming_t::next_farm() const {
    e_building_type best = BUILDING_NONE;
    int fewest = 0;
    int best_share = 1;
    for (size_t i = 0; i < _rules.farms.size(); ++i) {
        const e_building_type type = _rules.farms[i];
        const int count = city_building_stats().count_total(type);
        const int share = i < _rules.shares.size() ? std::max(1, _rules.shares[i]) : 1;
        if (scenario().building_allowed(type) && (best == BUILDING_NONE || count * best_share < fewest * share)) {
            best = type;
            fewest = count;
            best_share = share;
        }
    }
    return best;
}

bool governor_farming_t::wants_farm() const {
    const int people = city_population().current + _rules.people_ahead;
    return _rules.farm_people > 0 && farms() < _rules.max_farms && farms() * _rules.farm_people < people
           && next_farm() != BUILDING_NONE;
}

bool governor_farming_t::wants_camp() const {
    return _rules.camp_farms > 0 && scenario().building_allowed(BUILDING_WORK_CAMP)
           && city_building_stats().count_total(BUILDING_WORK_CAMP) * _rules.camp_farms < farms();
}

bool governor_farming_t::arable(tile2i tile, int size) {
    for (int i = 0; i < size * size; ++i) {
        const tile2i at(tile.x() + i % size, tile.y() + i / size);
        if (!map_grid_is_inside(at, vec2i{1, 1}) || !map_terrain_is(at, TERRAIN_FLOODPLAIN)
            || map_terrain_is(at, TERRAIN_ROAD_BLOCKED | TERRAIN_ROAD)) {
            return false;
        }
    }
    return true;
}

int governor_farming_t::fertility(tile2i tile) {
    return map_get_fertility_for_farm(tile);
}

tile2i governor_farming_t::farmland_center(const svector<e_building_type, 8>& farms) {
    int count = 0;
    int sum_x = 0;
    int sum_y = 0;
    for (const e_building_type type : farms) {
        buildings_valid_do(
          [&](building& b) {
              ++count;
              sum_x += b.tile.x();
              sum_y += b.tile.y();
          },
          type);
    }
    return count ? tile2i(sum_x / count, sum_y / count) : tile2i::invalid;
}
