#pragma once

#include "core/config_reflect.h"
#include "core/point.h"

#include <cstdint>

class building;

struct architect_coverage_config_t {
    int32_t full_value;
    int32_t daily_decay;
    int32_t covered_from;
};
ANK_CONFIG_STRUCT(architect_coverage_config_t, full_value, daily_decay, covered_from)

class city_architect_coverage_t {
public:
    void reload_config();
    void visit(tile2i tile, int radius) const;
    void decay() const;
    int value(tile2i tile) const;
    bool covered(const building& b, int covered_from) const;
    const architect_coverage_config_t& config() const { return _config; }

private:
    void decay_offsets(int first, int last) const;

    architect_coverage_config_t _config = {};
};

city_architect_coverage_t& city_architect_coverage();
