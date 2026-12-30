#pragma once

#include "core/config_reflect.h"
#include "core/point.h"
#include "game/governor_ground.h"

#include <functional>
#include <vector>

struct governor_crossing_rules_t {
    int land_per_100;
    int max_road;
    int tries;
    int guard_people;
    int sources;
    int source_funds;
};
ANK_CONFIG_STRUCT(governor_crossing_rules_t, land_per_100, max_road, tries, guard_people, sources, source_funds)

class governor_crossing_t {
public:
    struct site_t {
        tile2i near_bank;
        tile2i far_bank;
        tile2i road;
        int cost;
    };

    explicit governor_crossing_t(const governor_crossing_rules_t& rules) : _rules(rules) {}

    std::vector<site_t> sites(governor_ground_t& ground, tile2i entry, int people);
    std::vector<site_t> toward(governor_ground_t& ground, const std::function<bool(tile2i)>& wanted,
      const std::function<bool(tile2i)>& known);

private:
    struct land_t {
        int tiles = 0;
        int sum_x = 0;
        int sum_y = 0;
    };

    using far_cost_t = std::function<int(int land, tile2i road)>;

    void chart();
    int land_beside(tile2i site, tile2i& road) const;
    std::vector<site_t> crossings(governor_ground_t& ground, const far_cost_t& far_cost);

    const governor_crossing_rules_t& _rules;
    std::vector<int16_t> _owner;
    std::vector<land_t> _lands;
};
