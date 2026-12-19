#include "game/governor_shrines.h"

#include "building/building.h"
#include "building/building_house.h"
#include "city/buildings.h"
#include "core/calc.h"
#include "game/governor_site.h"
#include "grid/grid.h"

#include <algorithm>
#include <vector>

int governor_shrines_t::coverage_at(int distance) const {
    if (distance < 1 || distance > _rules.coverage_range) {
        return 0;
    }
    return std::max(0, _rules.coverage_next_to + _rules.coverage_falloff * (distance - 1));
}

int governor_shrines_t::reach() const {
    int reach = 0;
    while (reach < _rules.coverage_range && coverage_at(reach + 1) >= _rules.covered_from) {
        ++reach;
    }
    return reach;
}

int governor_shrines_t::gap(tile2i tile, int size, tile2i other, int other_size) {
    const int dx = std::max(other.x() - tile.x() - size + 1, tile.x() - other.x() - other_size + 1);
    const int dy = std::max(other.y() - tile.y() - size + 1, tile.y() - other.y() - other_size + 1);
    return std::max(dx, dy);
}

void governor_shrines_t::add_coverage(const building& shrine) const {
    grid_xx& grid = grids().get(e_grid_id::shrine_coverage);
    const int range = _rules.coverage_range;
    for (int dy = -range; dy < shrine.size + range; ++dy) {
        for (int dx = -range; dx < shrine.size + range; ++dx) {
            const tile2i tile(shrine.tile.x() + dx, shrine.tile.y() + dy);
            const int value = coverage_at(gap(tile, 1, shrine.tile, shrine.size));
            if (value > 0 && map_grid_is_inside(tile, 1)) {
                grid.set(tile, std::min(255, grid.get(tile) + value));
            }
        }
    }
}

void governor_shrines_t::update_coverage() const {
    grids().get(e_grid_id::shrine_coverage).clear();
    buildings_valid_do([this](building& b) {
        if (b.is_main() && b.is_shrine()) {
            add_coverage(b);
        }
    });
}

int governor_shrines_t::coverage(tile2i tile) const {
    return grids().get(e_grid_id::shrine_coverage).get(tile);
}

bool governor_shrines_t::covered(const building& house) const {
    for (int i = 0; i < house.size * house.size; ++i) {
        if (coverage(tile2i(house.tile.x() + i % house.size, house.tile.y() + i / house.size)) >= _rules.covered_from) {
            return true;
        }
    }
    return false;
}

tile2i governor_shrines_t::site(tile2i center, int radius, const std::function<bool(tile2i)>& spare) const {
    update_coverage();
    struct home_t {
        const building* house;
        int neighbours;
    };
    std::vector<home_t> homes;
    buildings_house_do([&](building_house* house) {
        building& b = house->base;
        if (b.is_main() && house->house_population() > 0 && calc_maximum_distance(b.tile, center) <= radius
            && !covered(b)) {
            homes.push_back({&b, 0});
        }
    });
    const int near = reach();
    for (home_t& home : homes) {
        home.neighbours = (int)std::count_if(homes.begin(), homes.end(), [&](const home_t& other) {
            return gap(home.house->tile, home.house->size, other.house->tile, other.house->size) <= near;
        });
    }
    std::stable_sort(homes.begin(), homes.end(),
      [](const home_t& a, const home_t& b) { return a.neighbours > b.neighbours; });
    for (const home_t& home : homes) {
        const building& house = *home.house;
        for (int distance = 1; distance <= near; ++distance) {
            for (int dy = -distance; dy < house.size + distance; ++dy) {
                for (int dx = -distance; dx < house.size + distance; ++dx) {
                    const tile2i tile(house.tile.x() + dx, house.tile.y() + dy);
                    if (gap(tile, 1, house.tile, house.size) == distance && governor_site_t::fits(tile, 1)
                        && spare(tile)) {
                        return tile;
                    }
                }
            }
        }
    }
    return tile2i::invalid;
}
