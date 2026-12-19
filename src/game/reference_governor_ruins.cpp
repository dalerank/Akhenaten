#include "game/reference_governor.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "grid/terrain.h"

#include <algorithm>

static constexpr int RUIN_ON_SITE = 1000;

bool reference_governor_t::ruin(tile2i tile) {
    return map_grid_is_inside(tile, 1) && map_terrain_is(tile, TERRAIN_RUBBLE)
           && !map_terrain_is(tile, TERRAIN_BUILDING);
}

int reference_governor_t::ruin_worth(reference_playthrough_t& ref, tile2i tile) const {
    if (_districts.reserved(tile) || ref.planned_at(tile)) {
        return RUIN_ON_SITE;
    }
    const int radius = _rules.ruins.radius;
    int homes = 0;
    for (int dy = -radius; dy <= radius; ++dy) {
        for (int dx = -radius; dx <= radius; ++dx) {
            const tile2i near(tile.x() + dx, tile.y() + dy);
            if (!map_grid_is_inside(near, 1)) {
                continue;
            }
            building* b = building_get(map_building_at(near));
            homes += b && b->is_valid() && b->dcast_house() ? 1 : 0;
        }
    }
    return homes;
}

std::vector<tile2i> reference_governor_t::ruin_patch(tile2i seed, int limit) const {
    std::vector<tile2i> patch = {seed};
    for (size_t i = 0; i < patch.size() && (int)patch.size() < limit; ++i) {
        const tile2i from = patch[i];
        const tile2i sides[] = {tile2i(from.x() + 1, from.y()), tile2i(from.x() - 1, from.y()),
          tile2i(from.x(), from.y() + 1), tile2i(from.x(), from.y() - 1)};
        for (const tile2i& side : sides) {
            if ((int)patch.size() < limit && ruin(side) && std::find(patch.begin(), patch.end(), side) == patch.end()) {
                patch.push_back(side);
            }
        }
    }
    return patch;
}

void reference_governor_t::check_ruins(reference_playthrough_t& ref) {
    if (!_rules.ruins.days || _day < _next_ruins_day || ref.built_today()) {
        return;
    }
    _next_ruins_day = _day + _rules.ruins.days;
    const int price = building_static_params::get(BUILDING_CLEAR_LAND).get_cost();
    const int spare = city_finance().treasury() - _rules.ruins.funds;
    if (spare < std::max(price, 1)) {
        return;
    }
    tile2i best = tile2i::invalid;
    int best_worth = 0;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            if (!ruin(tile)) {
                continue;
            }
            const int worth = ruin_worth(ref, tile);
            if (worth > best_worth) {
                best_worth = worth;
                best = tile;
            }
        }
    }
    if (!best.valid()) {
        return;
    }
    const int afford = price > 0 ? spare / price : _rules.ruins.tiles;
    const std::vector<tile2i> patch = ruin_patch(best, std::max(1, std::min(_rules.ruins.tiles, afford)));
    const int funds = city_finance().treasury();
    int cleared = 0;
    for (const tile2i& tile : patch) {
        ref.clear_tile(tile, 1);
        cleared += ruin(tile) ? 0 : 1;
    }
    governor_journal().why({{"cleared", cleared}, {"tiles", (int)patch.size()}, {"worth", best_worth},
      {"cost", funds - city_finance().treasury()}});
    governor_journal().placed(BUILDING_CLEAR_LAND, best, cleared > 0);
    ref._built_today = true;
    report(ref, "ruins", "cleared %d of %d tiles at %d,%d %s cost=%d funds=%d", cleared, (int)patch.size(), best.x(),
      best.y(), best_worth >= RUIN_ON_SITE ? "site" : "homes", funds - city_finance().treasury(),
      city_finance().treasury());
}
