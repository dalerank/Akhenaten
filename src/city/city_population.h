#pragma once

#include <cstdint>
#include "building/building_type.h"
#include "core/archive.h"

class building_house;

struct event_population_changed { int value; };

struct population_milestone {
    uint32_t pop;
    xstring title;
    xstring message;
};
ANK_CONFIG_STRUCT(population_milestone, pop, title, message)

enum e_house_goods_demand : uint8_t {
    HOUSE_DEMAND_POTTERY,
    HOUSE_DEMAND_JEWELRY,
    HOUSE_DEMAND_LINEN,
    HOUSE_DEMAND_BEER,
    HOUSE_DEMAND_COUNT
};

struct population_deaths_row {
    uint8_t health_min;
    xstring hint;
    std::array<int8_t, 10> per_age_decennium;
};
ANK_CONFIG_STRUCT(population_deaths_row, health_min, hint, per_age_decennium)

struct city_population_rules_t {
    std::array<int8_t, 10> births_per_age_decennium = { 0, 3, 16, 9, 2, 0, 0, 0, 0, 0 };
    svector<population_milestone, 16> milestones;
    svector<population_deaths_row, 11> deaths_per_health;
};
ANK_CONFIG_STRUCT(city_population_rules_t, births_per_age_decennium, milestones, deaths_per_health);

struct city_population_t {
    static constexpr int max_age = 100;
    static constexpr int age_decennia = 10;
    static constexpr int monthly_history = 2400;

    int32_t current;
    int32_t last_day_current;
    int32_t last_year;
    int32_t school_age;
    int32_t academy_age;
    int32_t working_age;
    struct {
        std::array<int32_t, monthly_history> values;
        int32_t next_index;
        int32_t count;
    } monthly;
    std::array<uint16_t, max_age> at_age;
    std::array<uint16_t, HOUSE_LEVEL_MAX> at_level;
    std::array<uint16_t, HOUSE_LEVEL_MAX> housing_type_counts;
    std::array<uint16_t, HOUSE_DEMAND_COUNT> houses_demanding_goods;

    int32_t yearly_update_requested;
    int32_t yearly_births;
    int32_t yearly_deaths;
    int32_t lost_removal;
    int32_t lost_homeless;
    int32_t lost_troop_request;
    int32_t last_change;
    int32_t total_all_years;
    int32_t total_years;
    int32_t average_per_year;
    int32_t highest_ever;
    int32_t total_capacity;
    int32_t room_in_houses;

    int32_t people_in_huts;
    int32_t people_in_shanties;
    int32_t people_in_residences;
    int32_t people_in_manors;
    int32_t percentage_plebs;

    int32_t last_used_house_add;
    int32_t last_used_house_remove;

    int get_people_in_age_decennium(int decennium) const;
    int get_people_of_working_age() const;
    int get_people_aged_between(int min, int max) const;
    int at_month(int max_months, int month) const;
    int total_housing_buildings() const;
    int houses_at_least(int min_level) const;
    int average_age() const;

    void reset();
    void add(int num_people);
    void remove(int num_people);
    void add_homeless(int num_people);
    void remove_homeless(int num_people);
    void remove_home_removed(int num_people);
    void reached_milestone(bool force);
    void calculate_educational_age();
    void check_consistency();

private:
    friend class population_sim_system;

    bool is_counted_house(const building_house* house) const;
    int death_percentage(int health, int decennium) const;
    void recalculate();
    void update_room();
    void update_day();
    void record_monthly();
    void count_at_levels();
    void housing_type_counts_update();
    void houses_demanding_goods_fill_from();
    void calculate_working_people();
    void request_yearly_update();
    void yearly_update();
    void yearly_advance_ages_and_calculate_deaths();
    void yearly_calculate_births();
    void yearly_recalculate();
    int add_to_houses(int num_people);
    int remove_from_houses(int num_people);
    void clear_capacity();
    void add_capacity(int people_in_house, int max_people);
    void add_to_census(int num_people);
    void remove_from_census(int num_people);
    void remove_from_census_in_age_decennium(int decennium, int num_people);
    int calculate_people_per_house_type();
};

ANK_CONFIG_PROPERTY(city_population_t, current, people_in_shanties, people_in_manors, highest_ever, yearly_births,
  yearly_deaths, room_in_houses, total_capacity)

city_population_t& city_population();
