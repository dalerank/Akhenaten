#pragma once

#include "building/building_house_demands.h"

struct culture_demands_t {
    int health;
    int religion;
    int education;
    int entertainment;
};
ANK_CONFIG_PROPERTY(culture_demands_t, health, religion, education, entertainment)

struct city_houses_t : house_demands {
    void reset();
    void reset_demands();
    culture_demands_t culture_demands() const;
    void update_health();
    void decay_tax_coverage();
    void decay_services();
    void decay_houses_covered();
    void calculate_culture_aggregates();
    void process_evolve();
    void evict_overcrowded();
    void change_happiness(int amount);
    void set_max_happiness(int max);
};

city_houses_t& city_houses();
