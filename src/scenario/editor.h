#pragma once

#include "game/resource.h"
#include "figure/formation.h"
#include "grid/point.h"

struct editor_request {
    int year;
    e_resource resource;
    int amount;
    int deadline_years;
    int kingdom;
};

struct editor_invasion {
    int year;
    int type;
    int amount;
    int from;
    e_formation_attack_type attack_type;
};

struct editor_price_change {
    int year;
    e_resource resource;
    int amount;
    int is_rise;
};

struct editor_demand_change {
    int year;
    int resource;
    int route_id;
    int is_rise;
};

class scenario_editor_t {
public:
    void create(int map_size);
    void set_native_images(int image_hut, int image_meeting, int image_crops);
    void request_get(int index, editor_request* request);
    void request_delete(int index);
    void request_save(int index, editor_request* request);
    void invasion_get(int index, editor_invasion* invasion);
    void invasion_delete(int index);
    void invasion_save(int index, editor_invasion* invasion);
    void price_change_get(int index, editor_price_change* price_change);
    void price_change_delete(int index);
    void price_change_save(int index, editor_price_change* price_change);
    void demand_change_get(int index, editor_demand_change* demand_change);
    void demand_change_delete(int index);
    void demand_change_save(int index, editor_demand_change* demand_change);
    void cycle_image(int forward);
    void cycle_climate();
    void update_subtitle(const char* new_description);
    void set_enemy(int enemy_id);
    void change_empire(int change);
    int is_building_allowed(int id) const;
    void toggle_building_allowed(int id);
    void set_player_rank(int rank);
    void set_initial_funds(int amount);
    void set_rescue_loan(int amount);
    void toggle_kingdom_supplies_grain();
    void toggle_flotsam();
    int milestone_year(int milestone_percentage) const;
    void set_milestone_year(int milestone_percentage, int year);
    void set_start_year(int year);
    void toggle_open_play();
    void toggle_culture();
    void set_culture(int goal);
    void toggle_prosperity();
    void set_prosperity(int goal);
    void toggle_monument();
    void set_monument(int goal);
    void toggle_kingdom();
    void set_kingdom(int goal);
    void toggle_population();
    void set_population(int goal);
    void toggle_time_limit();
    void set_time_limit(int years);
    void toggle_survival_time();
    void set_survival_time(int years);

    int earthquake_severity() const;
    void earthquake_cycle_severity();
    int earthquake_year() const;
    void earthquake_set_year(int year);
    int gladiator_revolt_enabled() const;
    int gladiator_revolt_year() const;
    void gladiator_revolt_toggle_enabled();
    void gladiator_revolt_set_year(int year);
    int sea_trade_problem_enabled() const;
    void sea_trade_problem_toggle_enabled();
    int land_trade_problem_enabled() const;
    void land_trade_problem_toggle_enabled();
    int raise_wages_enabled() const;
    void raise_wages_toggle_enabled();
    int lower_wages_enabled() const;
    void lower_wages_toggle_enabled();
    int contaminated_water_enabled() const;
    void contaminated_water_toggle_enabled();
    int iron_mine_collapse_enabled() const;
    void iron_mine_collapse_toggle_enabled();
    int clay_pit_flooded_enabled() const;
    void clay_pit_flooded_toggle_enabled();
    void set_entry_point(int x, int y);
    void set_exit_point(int x, int y);
    void set_river_entry_point(int x, int y);
    void set_river_exit_point(int x, int y);
    void clear_predator_herd_points();
    tile2i predator_herd_point(int id) const;
    void set_predator_herd_point(int id, int x, int y);
    void clear_fishing_points();
    tile2i fishing_point(int id) const;
    void set_fishing_point(int id, int x, int y);
    int count_invasion_points() const;
    void clear_invasion_points();
    tile2i land_invasion_point(int id) const;
    void set_land_invasion_point(int id, int x, int y);
    tile2i sea_invasion_point(int id) const;
    tile2i prey_herd_point(int id) const;
    tile2i disembark_point(int id) const;
    tile2i earthquake_point() const;
    void set_earthquake_point(int x, int y);
    void updated_terrain();
};

scenario_editor_t& scenario_editor();
