#include "game/governor_beauty.h"

#include "building/building_house.h"
#include "building/building_static_params.h"
#include "city/ratings.h"
#include "game/governor_site.h"
#include "grid/road_access.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

#include <algorithm>

bool governor_beauty_t::level_goal() {
    const auto& win = scenario().win_criteria;
    return win.housing_level.target() && win.housing_count.target();
}

bool governor_beauty_t::wanted() const {
    const auto& win = scenario().win_criteria;
    return level_goal()
           || (_rules.prosperity_over && win.prosperity.target()
               && city_ratings().prosperity_max < win.prosperity.goal + _rules.prosperity_over);
}

std::vector<governor_beauty_t::plain_house_t> governor_beauty_t::plain_houses() const {
    const auto& win = scenario().win_criteria;
    std::vector<plain_house_t> houses;
    const bool levels = level_goal();
    const int needed
      = levels ? building_house::get_model(win.housing_level.goal - 1).evolve_desirability + _rules.margin : 0;
    buildings_house_do([&](building_house* house) {
        if (house->base.is_main() && house->house_population() > 0) {
            const int wanted = levels ? needed : house->model().evolve_desirability + _rules.margin;
            houses.push_back({house->base.tile, house->base.size, wanted - house->base.current_desirability});
        }
    });
    std::stable_sort(houses.begin(), houses.end(),
      [](const plain_house_t& a, const plain_house_t& b) { return a.deficit < b.deficit; });
    if (levels) {
        houses.resize(std::min<size_t>(houses.size(), win.housing_count.goal + _rules.houses));
    }
    houses.erase(std::remove_if(houses.begin(), houses.end(), [](const plain_house_t& it) { return it.deficit <= 0; }),
      houses.end());
    if (!levels) {
        houses.resize(std::min<size_t>(houses.size(), _rules.houses));
    }
    return houses;
}

int governor_beauty_t::gap(tile2i tile, int size, const plain_house_t& house) {
    const int dx = std::max(house.tile.x() - tile.x() - size + 1, tile.x() - house.tile.x() - house.size + 1);
    const int dy = std::max(house.tile.y() - tile.y() - size + 1, tile.y() - house.tile.y() - house.size + 1);
    return std::max(dx, dy);
}

int governor_beauty_t::influence_at(e_building_type type, int distance) {
    const desirability_t::influence_t influence = building_static_params::get(type).desirability.to_influence();
    if (distance < 1 || distance > influence.range) {
        return 0;
    }
    return influence.value + (influence.step ? (distance - 1) / influence.step * influence.step_size : 0);
}

tile2i governor_beauty_t::site(e_building_type type, tile2i homes, const std::function<bool(tile2i)>& reserved) const {
    const std::vector<plain_house_t> houses = plain_houses();
    tile2i best = tile2i::invalid;
    int best_gain = 0;
    const int size = building_static_params::get(type).building_size;
    for (int dy = -_rules.radius; dy <= _rules.radius && !houses.empty(); ++dy) {
        for (int dx = -_rules.radius; dx <= _rules.radius; ++dx) {
            const tile2i tile(homes.x() + dx, homes.y() + dy);
            if (!governor_site_t::fits(tile, size)
                || map_terrain_exists_tile_in_radius_with_type(tile, size, 1, TERRAIN_FLOODPLAIN)
                || (!_rules.by_road
                    && map_closest_road_within_radius(tile, size, governor_site_t::HOUSE_ROAD_DISTANCE).valid())) {
                continue;
            }
            int gain = 0;
            for (const plain_house_t& house : houses) {
                const int distance = gap(tile, size, house);
                gain += std::clamp(influence_at(type, distance), 0, house.deficit);
            }
            if (gain <= best_gain) {
                continue;
            }
            bool free = true;
            for (int i = 0; i < size * size && free; ++i) {
                free = !reserved(tile2i(tile.x() + i % size, tile.y() + i / size));
            }
            if (free) {
                best_gain = gain;
                best = tile;
            }
        }
    }
    return best;
}
