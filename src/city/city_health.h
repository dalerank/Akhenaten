#pragma once

#include <cstdint>

#include "core/config_reflect.h"
#include "core/point.h"
#include "core/svector.h"
#include "core/xstring.h"
#include "game/simulation_time.h"
#include "scenario/climate.h"

struct event_city_disease { int absday; };

class building;
class building_house;

struct city_health_population_bonus {
    int32_t pop;
    int32_t bonus;
};
ANK_CONFIG_STRUCT(city_health_population_bonus, pop, bonus)

struct city_health_malaria_climate {
    e_climate climate;
    xstring hint;
    bool measure_water;
    int32_t water_distance;
    int32_t bonus;
    int32_t divisor;
};
ANK_CONFIG_STRUCT(city_health_malaria_climate, climate, hint, measure_water, water_distance, bonus, divisor)

struct city_health_warning {
    int32_t below;
    xstring falling;
    xstring rising;
};
ANK_CONFIG_STRUCT(city_health_warning, below, falling, rising)

struct city_health_rules_t {
    float coverage_factor = 0.01f;
    int32_t mortuary_points = 25;
    int32_t physician_points = 15;
    int32_t food_points = 10;
    int32_t second_food_points = 5;
    int32_t third_food_points = 5;
    int32_t physician_and_food_points = 40;
    int32_t monthly_step = 2;
    int32_t plague_house_days = 30;
    svector<city_health_population_bonus, 16> population_bonus;
    int32_t tutorial_health = 75;
    int32_t bast_altar_percentage = 105;
    int32_t sick_months = 2;
    int32_t risk_max = 1000;
    int32_t disease_health_level = 50;
    int32_t disease_health_weight = 2;
    int32_t malaria_marsh_distance = 55;
    int32_t malaria_marsh_weight = 2;
    svector<city_health_malaria_climate, 4> malaria_climates;
    int32_t malaria_radius_health_step = 20;
    int32_t malaria_max_radius = 4;
    svector<e_month, 12> malaria_radius_bonus_months;
    int32_t plague_chance = 40;
    int32_t warning_min_population = 300;
    int32_t warning_always_below = 20;
    svector<city_health_warning, 8> warnings;
};
ANK_CONFIG_STRUCT(city_health_rules_t, coverage_factor, mortuary_points, physician_points, food_points,
  second_food_points, third_food_points, physician_and_food_points, monthly_step, plague_house_days, population_bonus,
  tutorial_health, bast_altar_percentage, sick_months, risk_max, disease_health_level, disease_health_weight,
  malaria_marsh_distance, malaria_marsh_weight, malaria_climates, malaria_radius_health_step, malaria_max_radius,
  malaria_radius_bonus_months, plague_chance, warning_min_population, warning_always_below, warnings)

struct city_health_t {
    int32_t num_mortuary_workers;
    int32_t target_value = 50;
    int32_t value = 50;
    bool recompute_distances;
    int32_t plague_message_building;
    int32_t disease_message_building;
    int32_t malaria_message_building;

    static void infect_house(building& main);
    static void create_plague_carrier(const building& house);
    static void lower_disease_risk(building& b, int amount);
    static void lower_malaria_risk(building& b, int amount);

    void change(int amount);
    void start_disease(int total_people, bool force, int plague_people);
    bool start_plague(bool random_house);
    void start_house_risks(building& b);
    static void restore_house_risks(building& b, building& saved);
    int malaria_growth(const building_house& house) const;
    int months_to_malaria(const building_house& house) const;
    int malaria_radius() const;
    void update_month();
    void reset_mortuary_workers();
    void add_mortuary_workers(int amount);
    void update_coverage();
    void note_flood_distances();
    void reset();

private:
    void update_month_remake();
    void update_month_og();
    static void measure_distances(building_house& house, tile2i from, bool map_has_marsh, bool map_has_water);
    void update_house_risks(building_house& house);
    void spread_malaria(building_house& house);
    void decrease_plague_distance();
    void post_disease_messages();
    void show_health_warning(int old_value);
};

city_health_t& city_health();
