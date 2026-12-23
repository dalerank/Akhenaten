#include "game/governor_architects.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/buildings.h"
#include "city/city_architect_coverage.h"
#include "city/city_buildings.h"
#include "game/difficulty.h"
#include "grid/terrain.h"

#include <algorithm>

int governor_architects_t::daily_damage(const building& b) {
    const int_dcy& risk = building_static_params::get(b.type).damage_risk;
    return risk.value.size() > 1 ? risk.get() : difficulty().multiply_risk(risk.get());
}

int governor_architects_t::covered_from(const building& b) const {
    const architect_coverage_config_t& coverage = city_architect_coverage().config();
    if (_rules.risk_budget <= 0) {
        return _rules.covered_from > 0 ? _rules.covered_from : coverage.covered_from;
    }
    const int days = _rules.risk_budget / std::max(1, daily_damage(b));
    return std::max(1, coverage.full_value - coverage.daily_decay * days);
}

int governor_architects_t::gap(tile2i tile, int size, tile2i other, int other_size) {
    const int dx = std::max(other.x() - tile.x() - size + 1, tile.x() - other.x() - other_size + 1);
    const int dy = std::max(other.y() - tile.y() - size + 1, tile.y() - other.y() - other_size + 1);
    return std::max(dx, dy);
}

bool governor_architects_t::can_collapse(building& b) const {
    return b.is_main() && !b.damage_proof && building_static_params::get(b.type).damage_risk.get() > 0
           && b.type != BUILDING_HOUSE_CRUDE_HUT && b.type != BUILDING_HOUSE_STURDY_HUT
           && !map_terrain_is(b.tile, TERRAIN_FLOODPLAIN);
}

bool governor_architects_t::covered(const building& b) const {
    return city_architect_coverage().covered(b, covered_from(b));
}

governor_architects_t::choice_t governor_architects_t::choose(const std::function<bool(building&)>& wanted,
  const std::function<bool(building&)>& waiting, const std::function<bool(building&)>& eligible) const {
    std::vector<target_t> posts;
    buildings_valid_do([&](building& b) {
        if (b.is_main() && b.type == BUILDING_ARCHITECT_POST && waiting(b)) {
            posts.push_back({(int)b.id, b.tile, b.size, 0, 0, false});
        }
    });
    choice_t choice;
    std::vector<target_t> uncovered;
    buildings_valid_do([&](building& b) {
        if (!can_collapse(b) || !wanted(b) || covered(b)) {
            return;
        }
        const bool pending = std::any_of(posts.begin(), posts.end(),
          [&](const target_t& post) { return gap(b.tile, b.size, post.tile, post.size) <= _rules.cluster_reach; });
        if (pending) {
            ++choice.pending;
            return;
        }
        uncovered.push_back({(int)b.id, b.tile, b.size, daily_damage(b), 0, eligible(b)});
    });
    choice.uncovered = (int)uncovered.size();
    for (target_t& target : uncovered) {
        for (const target_t& other : uncovered) {
            if (gap(target.tile, target.size, other.tile, other.size) <= _rules.cluster_reach) {
                target.risk += other.damage;
            }
        }
    }
    uncovered.erase(std::remove_if(uncovered.begin(), uncovered.end(),
                      [&](const target_t& target) { return !target.eligible || target.risk < _rules.min_risk; }),
      uncovered.end());
    std::stable_sort(uncovered.begin(), uncovered.end(),
      [](const target_t& a, const target_t& b) { return a.risk > b.risk; });
    const size_t tries = std::max(1, _rules.tries);
    if (uncovered.size() > tries) {
        uncovered.resize(tries);
    }
    choice.targets = std::move(uncovered);
    return choice;
}
