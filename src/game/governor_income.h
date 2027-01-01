#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/point.h"
#include "core/svector.h"

#include <functional>

struct governor_income_rules_t {
    int funds;
    int people;
    int days;
    int palace_radius;
    svector<e_building_type, 8> sources;
};
ANK_CONFIG_STRUCT(governor_income_rules_t, funds, people, days, palace_radius, sources)

class governor_income_t {
public:
    explicit governor_income_t(const governor_income_rules_t& rules) : _rules(rules) {}

    bool wanted() const;
    int distance(tile2i road) const;
    tile2i site(e_building_type type, tile2i homes, const std::function<bool(tile2i)>& allowed = {}) const;
    static e_building_type missing_palace(e_building_type type);

private:
    static uint32_t source_terrain(e_building_type type);

    const governor_income_rules_t& _rules;
};
