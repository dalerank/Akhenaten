#pragma once

#include "building/building_type.h"
#include "core/archive.h"
#include "core/point.h"
#include "core/svector.h"

struct governor_site_rules_t {
    int housing_room;
    int housing_radius;
    int housing_population;
    int food_gap;
    int food_reach;
    int food_months;
    int food_days;
    int food_people;
    int retry_days;
    svector<e_building_type, 8> food_sources;
};
ANK_CONFIG_STRUCT(governor_site_rules_t, housing_room, housing_radius, housing_population, food_gap, food_reach,
  food_months, food_days, food_people, retry_days, food_sources)

class governor_site_t {
public:
    static constexpr int HOUSE_ROAD_DISTANCE = 2;

    explicit governor_site_t(const governor_site_rules_t& rules) : _rules(rules) {}

    int population_target() const;
    bool wants_housing() const;
    bool wants_granary() const;
    bool wants_food() const;

    tile2i find_center() const;
    tile2i food_tile(e_building_type type, tile2i from) const;
    tile2i food_site(e_building_type type, tile2i homes) const;
    tile2i granary_site(tile2i homes) const;

private:
    struct frontage_t {
        int lots;
        int water;
    };

    frontage_t frontage(tile2i road) const;
    int food_distance(tile2i road) const;
    bool food_staffed() const;
    static bool clear(tile2i tile);
    static bool grows_here(e_building_type type);
    static tile2i step_towards(tile2i from, tile2i to, int distance);

    const governor_site_rules_t& _rules;
};
