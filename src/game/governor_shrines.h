#pragma once

#include "core/config_reflect.h"
#include "core/point.h"

#include <functional>

class building;

struct governor_shrines_rules_t {
    int coverage_next_to;
    int coverage_falloff;
    int coverage_range;
    int covered_from;
};
ANK_CONFIG_STRUCT(governor_shrines_rules_t, coverage_next_to, coverage_falloff, coverage_range, covered_from)

class governor_shrines_t {
public:
    explicit governor_shrines_t(const governor_shrines_rules_t& rules) : _rules(rules) {}

    bool enabled() const { return _rules.coverage_range > 0; }
    void update_coverage() const;
    int coverage(tile2i tile) const;
    bool covered(const building& house) const;
    tile2i site(tile2i center, int radius, const std::function<bool(tile2i)>& spare) const;

private:
    int coverage_at(int distance) const;
    int reach() const;
    void add_coverage(const building& shrine) const;
    static int gap(tile2i tile, int size, tile2i other, int other_size);

    const governor_shrines_rules_t& _rules;
};
