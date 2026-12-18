#include "game/governor_site.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/buildings.h"
#include "city/city_animals.h"
#include "city/city_buildings.h"
#include "city/city_migration.h"
#include "city/city_population.h"
#include "city/city_resource.h"
#include "core/calc.h"
#include "figure/formation.h"
#include "game/governor_income.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

#include <algorithm>

static constexpr int NEW_HOUSE_PEOPLE = 5;
static const vec2i ROAD_SIDES[] = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}};

tile2i governor_site_t::moved(tile2i tile, int dx, int dy) {
    return tile2i(tile.x() + dx, tile.y() + dy);
}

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
    return _rules.housing_room > 0
           && population.current + population.room_in_houses < population_target() + _rules.housing_margin
           && population.room_in_houses < _rules.housing_room && scenario().building_allowed(BUILDING_HOUSE_VACANT_LOT);
}

bool governor_site_t::wants_granary() const {
    return _rules.food_months > 0 && city_population().current > 0 && scenario().building_allowed(BUILDING_GRANARY)
           && !city_building_stats().count_total(BUILDING_GRANARY);
}

bool governor_site_t::wants_food() const {
    return _rules.food_months > 0 && city_resource().food_supply_months < _rules.food_months
           && city_building_stats().count_total(BUILDING_GRANARY) > 0
           && staffed(_rules.food_sources, _rules.food_people);
}

governor_site_t::prey_t governor_site_t::count_prey() const {
    prey_t prey;
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        const formation* m = formations().get(i);
        if (!m->in_use || !m->is_herd || !figure_is_prey(m->figure_type) || prey.herds.full()) {
            continue;
        }
        prey.herds.push_back({m->home, m->num_figures, 0});
        prey.animals += m->num_figures;
    }
    buildings_valid_do(
      [&](building& b) {
          if (!b.is_main()) {
              return;
          }
          ++prey.lodges;
          prey.idle += !b.num_workers;
          prey_herd_t* nearest = nullptr;
          for (prey_herd_t& herd : prey.herds) {
              if (!nearest || calc_maximum_distance(b.tile, herd.home) < calc_maximum_distance(b.tile, nearest->home)) {
                  nearest = &herd;
              }
          }
          if (nearest) {
              ++nearest->lodges;
          }
      },
      BUILDING_HUNTING_LODGE);
    return prey;
}

int governor_site_t::prey_per_lodge() const {
    return _rules.prey_per_lodge > 0 ? _rules.prey_per_lodge : PREY_PER_LODGE;
}

int governor_site_t::lodges_wanted(const prey_t& prey) const {
    return (prey.animals + prey_per_lodge() - 1) / prey_per_lodge();
}

bool governor_site_t::wants_lodge(const prey_t& prey) const {
    return _rules.food_months > 0 && city_resource().food_supply_months < _rules.food_months && !prey.idle
           && prey.lodges < lodges_wanted(prey) && scenario().building_allowed(BUILDING_HUNTING_LODGE)
           && city_building_stats().count_total(BUILDING_GRANARY) > 0;
}

tile2i governor_site_t::lodge_site(const prey_t& prey, tile2i homes) const {
    const prey_herd_t* best = nullptr;
    for (const prey_herd_t& herd : prey.herds) {
        if (herd.lodges * prey_per_lodge() < herd.animals
            && (!best || calc_maximum_distance(homes, herd.home) < calc_maximum_distance(homes, best->home))) {
            best = &herd;
        }
    }
    return best ? step_towards(homes, best->home, _rules.food_reach) : tile2i::invalid;
}

bool governor_site_t::staffed(const svector<e_building_type, 8>& types, int people) {
    int producers = 0;
    int idle = 0;
    for (const e_building_type type : types) {
        buildings_valid_do(
          [&](building& b) {
              producers += b.is_main();
              idle += b.is_main() && !b.num_workers;
          },
          type);
    }
    const int enough = people ? 1 + city_population().current / people : producers + 1;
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
            total.water += map_terrain_is(tile, TERRAIN_GROUNDWATER);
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

tile2i governor_site_t::find_center(const governor_income_t& income) const {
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
            const int distance = std::max(food_distance(tile), income.distance(tile));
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

bool governor_site_t::fits(tile2i tile, int size) {
    if (!map_grid_is_inside(tile, vec2i{size, size})) {
        return false;
    }
    for (int i = 0; i < size * size; ++i) {
        const tile2i part = moved(tile, i % size, i / size);
        if (!clear(part) || !map_grid_is_inside_building_area(part)) {
            return false;
        }
    }
    return true;
}

governor_site_t::road_t governor_site_t::road_to(tile2i site, int size) const {
    road_t road;
    if (map_has_road_access(site, size)) {
        return road;
    }
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            if (map_terrain_is(tile, TERRAIN_ROAD)
                && (!road.from.valid() || calc_maximum_distance(site, tile) < calc_maximum_distance(site, road.from))) {
                road.from = tile;
            }
        }
    }
    if (!road.from.valid() || !routing().calculate_distances_for_building(ROUTED_BUILDING_ROAD, road.from)) {
        return {};
    }
    int shortest = _rules.road_reach + 1;
    for (int i = 0; i < size; ++i) {
        for (const tile2i tile : {tile2i(site.x() + i, site.y() - 1), tile2i(site.x() + i, site.y() + size),
               tile2i(site.x() - 1, site.y() + i), tile2i(site.x() + size, site.y() + i)}) {
            const int length = fits(tile, 1) ? routing().distance(tile) : 0;
            if (length > 0 && length < shortest) {
                shortest = length;
                road.to = tile;
            }
        }
    }
    return road.to.valid() ? road : road_t{};
}

bool governor_site_t::venue_corner(tile2i tile) {
    if (!clear(tile)) {
        return false;
    }
    for (const vec2i side : ROAD_SIDES) {
        const vec2i turn{-side.y, side.x};
        if (map_terrain_is(moved(tile, side.x, side.y), TERRAIN_ROAD)
            && map_terrain_is(moved(tile, turn.x, turn.y), TERRAIN_ROAD)
            && map_terrain_is(moved(tile, side.x + turn.x, side.y + turn.y), TERRAIN_ROAD)) {
            return true;
        }
    }
    return false;
}

bool governor_site_t::keeps_free(e_building_type type, tile2i tile) const {
    return _rules.street_length > 0 && type != BUILDING_BOOTH && venue_corner(tile);
}

governor_site_t::road_t governor_site_t::side_street(tile2i center) const {
    road_t best;
    int best_score = 0;
    auto run = [&](tile2i from, vec2i side) {
        int length = 0;
        while (length < _rules.street_length && fits(moved(from, side.x * (length + 1), side.y * (length + 1)), 1)) {
            ++length;
        }
        return length;
    };
    for (int dy = -_rules.housing_radius; dy <= _rules.housing_radius && _rules.street_length; ++dy) {
        for (int dx = -_rules.housing_radius; dx <= _rules.housing_radius; ++dx) {
            const tile2i tile = moved(center, dx, dy);
            if (!map_grid_is_inside(tile, vec2i{1, 1})) {
                continue;
            }
            if (venue_corner(tile)) {
                return {};
            }
            if (!map_terrain_is(tile, TERRAIN_ROAD)) {
                continue;
            }
            for (const vec2i side : {vec2i{1, 0}, vec2i{0, 1}}) {
                const int back = run(tile, {-side.x, -side.y});
                const int ahead = run(tile, side);
                const int score = (back + ahead) * _rules.housing_radius - calc_maximum_distance(center, tile);
                if (back + ahead >= _rules.street_length && score > best_score) {
                    best_score = score;
                    best = {moved(tile, -side.x * back, -side.y * back), moved(tile, side.x * ahead, side.y * ahead)};
                }
            }
        }
    }
    return best;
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
