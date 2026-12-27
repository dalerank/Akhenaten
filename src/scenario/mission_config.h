#pragma once

#include "building/building_type.h"
#include "core/archive.h"
#include "core/image_desc.h"
#include "core/image_groups.h"
#include "core/settings_vars.h"
#include "core/svector.h"
#include "core/vec2i.h"
#include "core/xstring.h"
#include "empire/type.h"
#include "figure/figure_type.h"
#include "game/difficulty.h"
#include "game/resource.h"
#include "game/simulation_time.h"
#include "scenario/scenario.h"
#include "scenario/scenario_event_manager.h"

struct mission_point_t {
    int x = 0;
    int y = 0;
};
ANK_CONFIG_REFLECT(mission_point_t, x, y)

struct mission_goods_t {
    static constexpr int no_amount = -1;

    e_resource resource = RESOURCE_NONE;
    int amount = 0;
};
ANK_CONFIG_REFLECT(mission_goods_t, resource, amount)

struct mission_herd_t {
    vec2i tile;
    e_figure_type animal = FIGURE_NONE;
    int count = 0;
    int radius = 0;
};
ANK_CONFIG_REFLECT(mission_herd_t, tile, animal, count, radius)

struct mission_choice_t {
    int id = -1;
    xstring name;
    image_desc image;
    vec2i tooltip;
    vec2i pos;
};
ANK_CONFIG_REFLECT(mission_choice_t, id, name, image, tooltip, pos)

struct mission_env_t {
    bool has_animals = true;
    bool flotsam_enabled = false;
    bool hide_nilometer = false;
    int gods_least_mood = 0;
    vec2i marshland_grow = {5, 10};
    vec2i tree_grow = {1, 2};
};
ANK_CONFIG_REFLECT(mission_env_t, has_animals, flotsam_enabled, hide_nilometer, gods_least_mood, marshland_grow,
  tree_grow)

struct mission_goal_t {
    bool enabled = false;
    int goal = 0;
};
ANK_CONFIG_REFLECT(mission_goal_t, enabled, goal)

struct mission_goals_t {
    mission_goal_t population;
    mission_goal_t culture;
    mission_goal_t prosperity;
    mission_goal_t monuments;
    mission_goal_t kingdom;
    mission_goal_t housing_count;
    mission_goal_t housing_level;
    mission_goal_t time_limit;
    mission_goal_t survival_time;
    int milestone25_year = 0;
    int milestone50_year = 0;
    int milestone75_year = 0;
    int next_mission = 0;
};
ANK_CONFIG_REFLECT(mission_goals_t, population, culture, prosperity, monuments, kingdom, housing_count, housing_level,
  time_limit, survival_time, milestone25_year, milestone50_year, milestone75_year, next_mission)

struct mission_city_t {
    using goods_list = svector<mission_goods_t, 16>;

    xstring name;
    e_empire_city kind = EMPIRE_CITY_EGYPTIAN;
    int idx = -1;
    vec2i pos;
    int route = 0;
    int cost_to_open = -1;
    bool is_open = false;
    bool by_sea = false;
    int trader_entry_delay = 0;
    vec2i ship_movement_delay;
    svector<e_resource, 16> produces;
    goods_list sells;
    goods_list buys;
    goods_list other_limits;
};
ANK_CONFIG_REFLECT(mission_city_t, name, kind, idx, pos, route, cost_to_open, is_open, by_sea, trader_entry_delay,
  ship_movement_delay, produces, sells, buys, other_limits)

struct mission_route_t {
    int route = -1;
    bool by_sea = false;
    int deviation = 0;
    svector<mission_point_t, 50> points;
};
ANK_CONFIG_REFLECT(mission_route_t, route, by_sea, deviation, points)

struct mission_label_t {
    xstring text;
    vec2i pos;
};
ANK_CONFIG_REFLECT(mission_label_t, text, pos)

struct mission_ornament_t {
    vec2i pos;
    xstring image;
    int image_id = 0;
    int expanded_image_id = 0;
};
ANK_CONFIG_REFLECT(mission_ornament_t, pos, image, image_id, expanded_image_id)

struct mission_config_t {
    using point_list = svector<mission_point_t, 16>;

    static constexpr int no_rank = -1;

    xstring title;
    xstring map_file;
    int player_rank = no_rank;
    int next_mission = 0;
    xstring briefing_speech;
    xstring victory_speech;
    vec2i choice_title;
    image_desc choice_background;
    image_desc choice_image;
    vec2i choice_image_pos;
    svector<mission_choice_t, 4> choice;

    int_dcy initial_funds;
    int_dcy rescue_loans;
    int_dcy debt_interest;
    int_dcy tax_percentage;
    bool reset_personal_savings = false;
    bool carry_infantry = false;
    bool carry_archers = false;
    bool carry_charioteers = false;
    bool carry_monuments = false;

    mission_env_t env;
    svector<e_building_type, BUILDING_MAX> buildings;
    svector<e_resource, RESOURCES_MAX> init_resources;
    mission_goals_t goals;
    scenario_start_ratings_t start_ratings;
    mission_city_t::goods_list burial_provisions;
    svector<xstring, 16> local_cults;

    vec2i entry_point = {-1, -1};
    vec2i exit_point = {-1, -1};
    vec2i river_entry_point = {-1, -1};
    vec2i river_exit_point = {-1, -1};
    vec2i earthquake_point = {-1, -1};
    point_list disembark_points;
    point_list fishing_points;
    point_list invasion_points_land;
    point_list invasion_points_sea;
    svector<mission_herd_t, 8> predators;
    svector<mission_herd_t, 8> prey;
    scenario_fog_of_war_t fog_of_war;
    svector<scenario_map_building_t, 160> map_buildings;

    svector<mission_city_t, 40> cities;
    svector<mission_route_t, 32> routes;
    svector<mission_ornament_t, 64> ornaments;
    svector<mission_label_t, 32> labels;
};
ANK_CONFIG_REFLECT(mission_config_t, title, map_file, player_rank, next_mission, briefing_speech, victory_speech,
  choice_title, choice_background, choice_image, choice_image_pos, choice, initial_funds, rescue_loans, debt_interest,
  tax_percentage, reset_personal_savings, carry_infantry, carry_archers, carry_charioteers, carry_monuments, env,
  buildings, init_resources, goals, start_ratings, burial_provisions, local_cults, entry_point, exit_point,
  river_entry_point, river_exit_point, earthquake_point, disembark_points, fishing_points, invasion_points_land,
  invasion_points_sea, predators, prey, fog_of_war, map_buildings, cities, routes, ornaments, labels)
