#pragma once

#include "building/building_type.h"
#include "core/archive.h"
#include "core/point.h"
#include "core/svector.h"

#include <vector>

struct governor_beauty_rules_t {
    int radius;
    int funds;
    int houses;
    int margin;
    svector<e_building_type, 8> types;
};
ANK_CONFIG_STRUCT(governor_beauty_rules_t, radius, funds, houses, margin, types)

class governor_beauty_t {
public:
    explicit governor_beauty_t(const governor_beauty_rules_t& rules) : _rules(rules) {}

    tile2i site(e_building_type type, tile2i homes) const;

private:
    struct plain_house_t {
        tile2i tile;
        int size;
        int deficit;
    };

    std::vector<plain_house_t> plain_houses() const;
    static int gap(tile2i tile, int size, const plain_house_t& house);
    static int influence_at(e_building_type type, int distance);

    const governor_beauty_rules_t& _rules;
};
