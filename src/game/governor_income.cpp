#include "game/governor_income.h"

#include "building/building_static_params.h"
#include "city/buildings.h"
#include "city/city_finance.h"
#include "core/calc.h"
#include "game/governor_ground.h"
#include "game/governor_site.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

#include <algorithm>

bool governor_income_t::wanted() const {
    return _rules.funds > 0 && city_finance().treasury() < _rules.funds
           && governor_site_t::staffed(_rules.sources, _rules.people);
}

int governor_income_t::distance(tile2i road) const {
    int worst = -1;
    for (const e_building_type type : _rules.sources) {
        const tile2i tile = scenario().building_allowed(type) ? site(type, road) : tile2i::invalid;
        if (tile.valid()) {
            worst = std::max(worst, calc_maximum_distance(road, tile));
        }
    }
    return worst;
}

e_building_type governor_income_t::missing_palace(e_building_type type) {
    if (building_static_params::get(type).output.resource != RESOURCE_GOLD) {
        return BUILDING_NONE;
    }
    const std::initializer_list<e_building_type> palaces
      = {BUILDING_VILLAGE_PALACE, BUILDING_TOWN_PALACE, BUILDING_CITY_PALACE};
    if (city_building_stats().count_total(palaces)) {
        return BUILDING_NONE;
    }
    for (const e_building_type palace : palaces) {
        if (scenario().building_allowed(palace)) {
            return palace;
        }
    }
    return BUILDING_NONE;
}

uint32_t governor_income_t::source_terrain(e_building_type type) {
    const building_planner_need_rule& needs = building_static_params::get(type).needs;
    return needs.ore ? TERRAIN_ORE : needs.rock ? TERRAIN_ROCK : 0;
}

tile2i governor_income_t::site(e_building_type type, tile2i homes, const std::function<bool(tile2i)>& allowed) const {
    const int size = building_static_params::get(type).building_size;
    const uint32_t source = source_terrain(type);
    const e_resource output = building_static_params::get(type).output.resource;
    bool deposits = false;
    for (int i = 0; i < map_grid_width() * map_grid_height() && source && !deposits; ++i) {
        deposits = governor_ground_t::deposit(output, tile2i(i % map_grid_width(), i / map_grid_width())) > 0;
    }
    const auto on_deposit = [&](tile2i tile) {
        for (int i = 0; i < size * size; ++i) {
            if (governor_ground_t::deposit(output, tile2i(tile.x() + i % size, tile.y() + i / size)) > 0) {
                return true;
            }
        }
        return false;
    };
    tile2i best = tile2i::invalid;
    for (int y = 0; y < map_grid_height() && source; ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            if (best.valid() && calc_maximum_distance(homes, tile) >= calc_maximum_distance(homes, best)) {
                continue;
            }
            if (governor_site_t::fits(tile, size) && map_terrain_exists_tile_in_radius_with_type(tile, size, 1, source)
                && (!deposits || on_deposit(tile)) && (!allowed || allowed(tile))) {
                best = tile;
            }
        }
    }
    return best;
}
