#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/point.h"
#include "core/svector.h"

#include <functional>
#include <vector>

struct governor_beauty_rules_t {
    int radius;
    int people;
    int funds;
    int houses;
    int margin;
    int by_road;
    int prosperity_over;
    int days;
    int strip;
    svector<e_building_type, 4> decor;
    svector<e_building_type, 8> types;
};
ANK_CONFIG_STRUCT(governor_beauty_rules_t, radius, people, funds, houses, margin, by_road, prosperity_over, days, strip,
  decor, types)

class governor_beauty_t {
public:
    explicit governor_beauty_t(const governor_beauty_rules_t& rules) : _rules(rules) {}

    bool wanted() const;
    tile2i site(e_building_type type, tile2i homes, const std::function<bool(tile2i)>& reserved) const;
    std::vector<tile2i> strip(e_building_type type, tile2i homes, const std::function<bool(tile2i)>& reserved) const;

private:
    struct plain_house_t {
        tile2i tile;
        int size;
        int deficit;
    };

    static bool level_goal();
    std::vector<plain_house_t> plain_houses() const;
    static int gap(tile2i tile, int size, const plain_house_t& house);
    static bool takes_decor(e_building_type type, tile2i tile);
    static int gain_at(e_building_type type, tile2i tile, int size, const std::vector<plain_house_t>& houses);
    static int influence_at(e_building_type type, int distance);

    const governor_beauty_rules_t& _rules;
};
