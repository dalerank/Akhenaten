#pragma once

#include "core/config_reflect.h"
#include "core/point.h"

#include <functional>
#include <vector>

class building;

struct governor_architects_rules_t {
    int by_coverage;
    int covered_from;
    int risk_budget;
    int cluster_reach;
    int place_radius;
    int tries;
    int grace_days;
    int retry_days;
    int min_risk;
};
ANK_CONFIG_STRUCT(governor_architects_rules_t, by_coverage, covered_from, risk_budget, cluster_reach, place_radius,
  tries, grace_days, retry_days, min_risk)

class governor_architects_t {
public:
    struct target_t {
        int bid;
        tile2i tile;
        int size;
        int damage;
        int risk;
        bool eligible;
    };

    struct choice_t {
        std::vector<target_t> targets;
        int uncovered = 0;
        int pending = 0;
    };

    explicit governor_architects_t(const governor_architects_rules_t& rules) : _rules(rules) {}

    bool enabled() const { return _rules.by_coverage > 0; }
    int place_radius() const { return _rules.place_radius; }
    int grace_days() const { return _rules.grace_days; }
    int retry_days() const { return _rules.retry_days; }
    bool can_collapse(building& b) const;
    bool covered(const building& b) const;
    choice_t choose(const std::function<bool(building&)>& wanted, const std::function<bool(building&)>& waiting,
      const std::function<bool(building&)>& eligible) const;
    static int gap(tile2i tile, int size, tile2i other, int other_size);

private:
    int covered_from(const building& b) const;
    static int daily_damage(const building& b);

    const governor_architects_rules_t& _rules;
};
