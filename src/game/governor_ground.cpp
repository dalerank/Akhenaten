#include "game/governor_ground.h"

#include "figure/figure_type.h"
#include "grid/building.h"
#include "grid/copper.h"
#include "grid/gems.h"
#include "grid/golden.h"
#include "grid/granite.h"
#include "grid/grid.h"
#include "grid/limestone.h"
#include "grid/routing/routing.h"
#include "grid/sandstone.h"
#include "grid/stone.h"
#include "grid/terrain.h"

#include <algorithm>
#include <deque>

const vec2i governor_ground_t::SIDES[4] = {{0, -1}, {1, 0}, {0, 1}, {-1, 0}};

static constexpr int16_t UNKNOWN = -1;

bool governor_ground_t::inside(tile2i tile) {
    return tile.valid() && map_grid_is_inside(tile, vec2i{1, 1}) && map_grid_is_inside_building_area(tile);
}

bool governor_ground_t::clear(tile2i tile) {
    return !map_terrain_is(tile, TERRAIN_NOT_CLEAR | TERRAIN_FLOODPLAIN);
}

bool governor_ground_t::road(tile2i tile) {
    return map_terrain_is(tile, TERRAIN_ROAD);
}

void governor_ground_t::survey(tile2i entry) {
    _land.assign(GRID_SIZE_TOTAL, 0);
    std::deque<tile2i> open;
    auto visit = [&](tile2i tile) {
        if (!tile.valid() || !map_grid_inside_map_area(tile.grid_offset()) || _land[tile.grid_offset()]
            || map_terrain_is(tile, TERRAIN_WATER | TERRAIN_ROCK | TERRAIN_DUNE)) {
            return;
        }
        _land[tile.grid_offset()] = 1;
        open.push_back(tile);
    };
    visit(entry);
    while (!open.empty()) {
        const tile2i tile = open.front();
        open.pop_front();
        for (const vec2i side : SIDES) {
            visit(tile2i(tile.x() + side.x, tile.y() + side.y));
        }
    }
}

bool governor_ground_t::reachable(tile2i tile) const {
    return inside(tile) && surveyed() && _land[tile.grid_offset()];
}

bool governor_ground_t::buildable(tile2i tile) const {
    return reachable(tile) && clear(tile);
}

tile2i governor_ground_t::middle() const {
    int count = 0;
    int sum_x = 0;
    int sum_y = 0;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            if (buildable(tile2i(x, y))) {
                ++count;
                sum_x += x;
                sum_y += y;
            }
        }
    }
    return count ? tile2i(sum_x / count, sum_y / count) : tile2i::invalid;
}

void governor_ground_t::spread(const std::function<bool(tile2i)>& barred, const std::vector<tile2i>& planned) {
    _distance.assign(GRID_SIZE_TOTAL, UNKNOWN);
    std::deque<tile2i> open;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            if (reachable(tile) && road(tile) && !map_terrain_is(tile, TERRAIN_BUILDING) && !barred(tile)) {
                _distance[tile.grid_offset()] = 0;
                open.push_back(tile);
            }
        }
    }
    for (const tile2i& tile : planned) {
        if (_distance[tile.grid_offset()] == UNKNOWN) {
            _distance[tile.grid_offset()] = 0;
            open.push_back(tile);
        }
    }
    while (!open.empty()) {
        const tile2i tile = open.front();
        open.pop_front();
        for (const vec2i side : SIDES) {
            const tile2i next(tile.x() + side.x, tile.y() + side.y);
            if (!reachable(next) || _distance[next.grid_offset()] != UNKNOWN
                || map_terrain_is(next, TERRAIN_ROAD_BLOCKED | TERRAIN_ROAD) || map_building_at(next) || barred(next)
                || !paves(next, side) || !straight(tile, side)) {
                continue;
            }
            _distance[next.grid_offset()] = _distance[tile.grid_offset()] + 1;
            open.push_back(next);
        }
    }
}

void governor_ground_t::walk(tile2i start, const std::function<bool(tile2i)>& barred) {
    _distance.assign(GRID_SIZE_TOTAL, UNKNOWN);
    if (!inside(start)) {
        return;
    }
    std::deque<tile2i> open{start};
    _distance[start.grid_offset()] = 0;
    while (!open.empty()) {
        const tile2i tile = open.front();
        open.pop_front();
        for (const vec2i side : SIDES) {
            const tile2i next(tile.x() + side.x, tile.y() + side.y);
            if (!reachable(next) || _distance[next.grid_offset()] != UNKNOWN) {
                continue;
            }
            const bool open_ground = barred && !map_terrain_is(next, TERRAIN_ROAD_BLOCKED | TERRAIN_FLOODPLAIN)
                                     && !barred(next) && paves(next, side) && straight(tile, side);
            if (road(next) || open_ground) {
                _distance[next.grid_offset()] = _distance[tile.grid_offset()] + 1;
                open.push_back(next);
            }
        }
    }
}

int governor_ground_t::linked() const {
    return (int)std::count_if(_distance.begin(), _distance.end(), [](int16_t it) { return it != UNKNOWN; });
}

int governor_ground_t::distance(tile2i tile) const {
    return inside(tile) && !_distance.empty() ? _distance[tile.grid_offset()] : UNKNOWN;
}

int governor_ground_t::link(tile2i site, int size, tile2i& from) const {
    return link(site, vec2i{size, size}, from);
}

int governor_ground_t::link(tile2i site, vec2i size, tile2i& from) const {
    int best = UNKNOWN;
    for (int i = 0; i < std::max(size.x, size.y); ++i) {
        const tile2i sides[4] = {tile2i(site.x() + i, site.y() - 1), tile2i(site.x() + size.x, site.y() + i),
          tile2i(site.x() + i, site.y() + size.y), tile2i(site.x() - 1, site.y() + i)};
        for (int side = 0; side < 4; ++side) {
            if (i >= (side % 2 ? size.y : size.x)) {
                continue;
            }
            const tile2i tile = sides[side];
            const int length = distance(tile);
            if (length >= 0 && (best < 0 || length < best)) {
                best = length;
                from = tile;
            }
        }
    }
    return best;
}

std::vector<tile2i> governor_ground_t::path(tile2i from) const {
    std::vector<tile2i> tiles;
    tile2i tile = from;
    while (distance(tile) > 0) {
        tiles.push_back(tile);
        for (const vec2i side : SIDES) {
            const tile2i next(tile.x() + side.x, tile.y() + side.y);
            if (distance(next) == distance(tile) - 1) {
                tile = next;
                break;
            }
        }
    }
    return tiles;
}

bool governor_ground_t::shoulder(tile2i tile) {
    return !map_terrain_is(tile, TERRAIN_FLOODPLAIN)
           && map_terrain_has_adjecent_with_type(tile.grid_offset(), TERRAIN_FLOODPLAIN);
}

bool governor_ground_t::straight(tile2i tile, vec2i side) {
    return !shoulder(tile) || road(tile)
           || map_terrain_is(tile2i(tile.x() + side.x, tile.y() + side.y), TERRAIN_FLOODPLAIN)
           || map_terrain_is(tile2i(tile.x() - side.x, tile.y() - side.y), TERRAIN_FLOODPLAIN);
}

bool governor_ground_t::paves(tile2i tile, vec2i side) {
    return straight(tile, side) && routing().can_place_initial_road_or_canal(tile.grid_offset(), false);
}

bool governor_ground_t::harvest(e_resource resource, tile2i tile) {
    switch (resource) {
    case RESOURCE_REEDS:
        return map_terrain_all_tiles_in_radius_are(tile, 1, 1, TERRAIN_MARSHLAND);
    case RESOURCE_TIMBER:
        return map_terrain_is(tile, TERRAIN_TREE);
    default:
        return false;
    }
}

std::vector<int16_t> governor_ground_t::harvest_walks(e_resource resource) const {
    std::vector<int16_t> walks(GRID_SIZE_TOTAL, UNKNOWN);
    std::deque<tile2i> open;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            if (reachable(tile) && harvest(resource, tile)) {
                walks[tile.grid_offset()] = 0;
                open.push_back(tile);
            }
        }
    }
    while (!open.empty()) {
        const tile2i tile = open.front();
        open.pop_front();
        for (const vec2i side : SIDES) {
            const tile2i next(tile.x() + side.x, tile.y() + side.y);
            if (reachable(next) && walks[next.grid_offset()] == UNKNOWN
                && routing().passable_by_usage(TERRAIN_USAGE_PREFER_ROADS, next.grid_offset())) {
                walks[next.grid_offset()] = walks[tile.grid_offset()] + 1;
                open.push_back(next);
            }
        }
    }
    return walks;
}

int governor_ground_t::deposit(e_resource resource, tile2i tile) {
    const int offset = tile.grid_offset();
    switch (resource) {
    case RESOURCE_GRANITE:
        return map_get_granite(offset);
    case RESOURCE_SANDSTONE:
        return map_get_sandstone(offset);
    case RESOURCE_LIMESTONE:
        return map_get_limestone(offset);
    case RESOURCE_STONE:
        return map_get_stone(offset);
    case RESOURCE_GEMS:
        return map_get_gems(offset);
    case RESOURCE_COPPER:
        return map_get_copper(offset);
    case RESOURCE_GOLD:
        return map_get_golden(offset);
    default:
        return 0;
    }
}
