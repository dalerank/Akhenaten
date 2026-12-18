#include "game/governor_crossing.h"

#include "building/building_ferry.h"
#include "core/calc.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "grid/water.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <deque>

static constexpr int16_t NO_LAND = -1;
static constexpr int FERRY_SIZE = 2;

void governor_crossing_t::chart() {
    _owner.assign(GRID_SIZE_TOTAL, NO_LAND);
    _lands.clear();
    governor_ground_t ground;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i start(x, y);
            if (!governor_ground_t::inside(start) || !governor_ground_t::clear(start)
                || _owner[start.grid_offset()] != NO_LAND) {
                continue;
            }
            ground.survey(start);
            land_t land;
            for (int ty = 0; ty < map_grid_height(); ++ty) {
                for (int tx = 0; tx < map_grid_width(); ++tx) {
                    const tile2i tile(tx, ty);
                    if (!ground.reachable(tile)) {
                        continue;
                    }
                    _owner[tile.grid_offset()] = (int16_t)_lands.size();
                    if (governor_ground_t::clear(tile)) {
                        ++land.tiles;
                        land.sum_x += tx;
                        land.sum_y += ty;
                    }
                }
            }
            _lands.push_back(land);
        }
    }
}

int governor_crossing_t::land_beside(tile2i site, tile2i& road) const {
    int best = NO_LAND;
    int nearest = 0;
    for (int i = 0; i < FERRY_SIZE; ++i) {
        for (const tile2i tile : {tile2i(site.x() + i, site.y() - 1), tile2i(site.x() + FERRY_SIZE, site.y() + i),
               tile2i(site.x() + i, site.y() + FERRY_SIZE), tile2i(site.x() - 1, site.y() + i)}) {
            if (!governor_ground_t::inside(tile) || !governor_ground_t::clear(tile)
                || _owner[tile.grid_offset()] == NO_LAND) {
                continue;
            }
            const land_t& land = _lands[_owner[tile.grid_offset()]];
            const int distance = calc_maximum_distance(tile, tile2i(land.sum_x / land.tiles, land.sum_y / land.tiles));
            if (best == NO_LAND || distance < nearest) {
                best = _owner[tile.grid_offset()];
                nearest = distance;
                road = tile;
            }
        }
    }
    return best;
}

std::vector<governor_crossing_t::site_t> governor_crossing_t::sites(governor_ground_t& ground, tile2i entry,
  int people) {
    std::vector<site_t> found;
    if (!_rules.land_per_100 || !scenario().building_allowed(BUILDING_FERRY)) {
        return found;
    }
    chart();
    const int wanted = people * _rules.land_per_100 / 100;
    int home = 0;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            home += ground.buildable(tile2i(x, y));
        }
    }
    int widest = home;
    for (const land_t& land : _lands) {
        widest = std::max(widest, land.tiles);
    }
    if (home >= wanted || widest == home) {
        return found;
    }
    return crossings(ground, [&](int owner, tile2i road) {
        const land_t& land = _lands[owner];
        if (land.tiles != widest || ground.reachable(road)) {
            return -1;
        }
        return calc_maximum_distance(road, tile2i(land.sum_x / land.tiles, land.sum_y / land.tiles));
    });
}

std::vector<governor_crossing_t::site_t> governor_crossing_t::toward(governor_ground_t& ground,
  const std::function<bool(tile2i)>& wanted, const std::function<bool(tile2i)>& known) {
    std::vector<site_t> found;
    if (!scenario().building_allowed(BUILDING_FERRY)) {
        return found;
    }
    chart();
    std::vector<int16_t> steps(GRID_SIZE_TOTAL, NO_LAND);
    std::deque<tile2i> open;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            if (governor_ground_t::inside(tile) && _owner[tile.grid_offset()] != NO_LAND && !known(tile)
                && wanted(tile)) {
                steps[tile.grid_offset()] = 0;
                open.push_back(tile);
            }
        }
    }
    if (open.empty()) {
        return found;
    }
    while (!open.empty()) {
        const tile2i tile = open.front();
        open.pop_front();
        for (const vec2i side : governor_ground_t::SIDES) {
            const tile2i next(tile.x() + side.x, tile.y() + side.y);
            if (governor_ground_t::inside(next) && steps[next.grid_offset()] == NO_LAND
                && _owner[next.grid_offset()] == _owner[tile.grid_offset()]) {
                steps[next.grid_offset()] = steps[tile.grid_offset()] + 1;
                open.push_back(next);
            }
        }
    }
    return crossings(ground, [&](int, tile2i road) { return known(road) ? NO_LAND : (int)steps[road.grid_offset()]; });
}

std::vector<governor_crossing_t::site_t> governor_crossing_t::crossings(governor_ground_t& ground,
  const far_cost_t& far_cost) {
    std::vector<site_t> found;
    ground.spread([](tile2i) { return false; });
    const auto& ferry = building_ferry::current_params();
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i near_bank(x, y);
            tile2i from = tile2i::invalid;
            const int length = map_grid_is_inside(near_bank, vec2i{FERRY_SIZE, FERRY_SIZE})
                                 ? ground.link(near_bank, FERRY_SIZE, from)
                                 : -1;
            if (length < 0 || length > _rules.max_road) {
                continue;
            }
            const shore_orientation shore = map_shore_determine_orientation(near_bank, FERRY_SIZE, false);
            if (!shore.match) {
                continue;
            }
            tile2i near_water;
            if (!map_water_tile_next_to(near_bank, FERRY_SIZE, near_water)) {
                continue;
            }
            const vec2i ahead = governor_ground_t::SIDES[shore.orientation_absolute];
            for (int along = FERRY_SIZE; along <= ferry.route_max_length; ++along) {
                const int width = std::min<int>(along, ferry.route_fan_half_width);
                for (int side = -width; side <= width; ++side) {
                    const tile2i far_bank(near_bank.x() + ahead.x * along + (ahead.y ? side : 0),
                      near_bank.y() + ahead.y * along + (ahead.x ? side : 0));
                    if (!map_grid_is_inside(far_bank, vec2i{FERRY_SIZE, FERRY_SIZE})) {
                        continue;
                    }
                    const shore_orientation facing = map_shore_determine_orientation(far_bank, FERRY_SIZE, false);
                    tile2i road = tile2i::invalid;
                    tile2i far_water;
                    if (!facing.match || facing.orientation_absolute != (shore.orientation_absolute + 2) % 4
                        || !map_water_tile_next_to(far_bank, FERRY_SIZE, far_water)
                        || (ahead.x ? far_water.y() != near_water.y() : far_water.x() != near_water.x())) {
                        continue;
                    }
                    const int owner = land_beside(far_bank, road);
                    const int beyond = owner == NO_LAND ? NO_LAND : far_cost(owner, road);
                    if (beyond < 0) {
                        continue;
                    }
                    found.push_back({near_bank, far_bank, road, length + along + beyond});
                }
            }
        }
    }
    std::stable_sort(found.begin(), found.end(), [](const site_t& a, const site_t& b) { return a.cost < b.cost; });
    found.resize(std::min<size_t>(found.size(), _rules.tries));
    return found;
}
