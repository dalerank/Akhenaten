#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/point.h"
#include "core/svector.h"
#include "game/governor_architects.h"
#include "game/governor_shrines.h"

struct governor_site_rules_t {
    int housing_room;
    int housing_margin;
    int housing_radius;
    int housing_population;
    int food_gap;
    int food_reach;
    int food_months;
    int food_days;
    int food_people;
    int retry_days;
    svector<e_building_type, 8> food_sources;
    int road_reach;
    int street_length;
    int prey_per_lodge;
    governor_shrines_rules_t shrines;
    governor_architects_rules_t architects;
};
ANK_CONFIG_STRUCT(governor_site_rules_t, housing_room, housing_margin, housing_radius, housing_population, food_gap,
  food_reach, food_months, food_days, food_people, retry_days, food_sources, road_reach, street_length, prey_per_lodge,
  shrines, architects)

class governor_income_t;

class governor_site_t {
public:
    static constexpr int HOUSE_ROAD_DISTANCE = 2;
    static constexpr int PREY_PER_LODGE = 5;

    struct prey_herd_t {
        tile2i home = tile2i::invalid;
        int animals = 0;
        int lodges = 0;
    };

    struct prey_t {
        svector<prey_herd_t, 8> herds;
        int animals = 0;
        int lodges = 0;
        int idle = 0;
    };

    explicit governor_site_t(const governor_site_rules_t& rules) : _rules(rules) {}

    int population_target() const;
    bool wants_housing() const;
    bool wants_granary() const;
    bool wants_food() const;

    prey_t count_prey() const;
    int prey_per_lodge() const;
    int lodges_wanted(const prey_t& prey) const;
    bool wants_lodge(const prey_t& prey) const;
    tile2i lodge_site(const prey_t& prey, tile2i homes) const;

    tile2i find_center(const governor_income_t& income) const;
    tile2i food_tile(e_building_type type, tile2i from) const;
    tile2i food_site(e_building_type type, tile2i homes) const;
    tile2i granary_site(tile2i homes) const;

    struct road_t {
        tile2i from = tile2i::invalid;
        tile2i to = tile2i::invalid;
    };
    road_t road_to(tile2i site, int size) const;
    road_t side_street(tile2i center) const;
    bool keeps_free(e_building_type type, tile2i tile) const;

    static bool staffed(const svector<e_building_type, 8>& types, int people);
    static bool fits(tile2i tile, int size);

private:
    struct frontage_t {
        int lots;
        int water;
    };

    frontage_t frontage(tile2i road) const;
    int food_distance(tile2i road) const;
    static bool venue_corner(tile2i tile);
    static tile2i moved(tile2i tile, int dx, int dy);
    static bool clear(tile2i tile);
    static bool grows_here(e_building_type type);
    static tile2i step_towards(tile2i from, tile2i to, int distance);

    const governor_site_rules_t& _rules;
};
