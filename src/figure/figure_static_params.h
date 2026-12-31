#pragma once

#include "figure/figure_type.h"
#include "figure/action.h"
#include "figure/figure_common.h"
#include "core/animation.h"
#include "sound/sound_walker.h"
#include "building/building_fwd.h"
#include "city/constants.h"
#include "overlays/city_overlay_fwd.h"

// OG military.h FIGURE_CORPSE_LAST_TICK 127: figure_combat_handle_corpse removes the corpse on tick 128.
enum e_figure_corpse { FIGURE_CORPSE_TICKS = 128 };

struct figure_static_params;

struct figure_config_model {
    const config_reflect::struct_info* own_params = nullptr;
    bool has_class = false;
    uint32_t base_offset = 0;

    const uint8_t* own_data(const figure_static_params& params) const { return (const uint8_t*)&params - base_offset; }
};

struct figure_static_params {
    static figure_static_params dummy;

    e_figure_type ftype;
    pcstr name;

    e_terrain_usage terrain_usage;
    animations_t animations;
    figure_sounds_t sounds;
    int max_roam_length;
    uint8_t speed_mult;
    metainfo meta;
    e_permission permission;
    bool is_enemy;
    bool is_soldier;
    bool is_predator;
    bool use_cart;
    e_figure_category category;
    int max_damage;
    int attack_value;
    int defense_value;
    int8_t missile_defense_value;
    int8_t missile_attack_value;
    int16_t missile_delay;
    int8_t missile_range;
    uint16_t corpse_time_delay;
    bool render_on_flat_tiles;
    bool record_path;
    bool can_cross_ferry;
    bool can_move_by_water;
    bool boards_ferry; // wait for / ride ferry boat (carts); immigrants walk the lane
    bool ignores_roadblocks;
    int ferry_wait_action;
    int ferry_ride_action;
    int ferry_reroute_action = ACTION_8_RECALCULATE;
    int own_height_action;
    bool docker_cart;
    bool ignored_by_enemy_missiles;
    bool no_portrait;
    uint8_t image_directions = 0;
    int16_t image_offset = 0;
    bool image_shadow = false;
    int flight_speed = 0;
    int flight_ticks = 0;
    e_overlay overlay = OVERLAY_NONE;
    // OG scenario_climate.c climate_animals[].max_figures: a herd point spawns this many, no roll.
    uint8_t herd_size = 0;
    e_minimap_figure_color minimap_color = FIGURE_COLOR_NONE;

    static void set(e_figure_type, const figure_static_params &);
    static const figure_static_params &get(e_figure_type);
    static figure_static_params &ref(e_figure_type);
    static figure_config_model& config_model(e_figure_type);
    static bool has_das_config(e_figure_type);
    static void load_das_config(e_figure_type, figure_static_params&);

    void initialize();
    void script_loaded();

    inline int first_img(const xstring &anim_key) const { return animations[anim_key].first_img(); }
};
ANK_CONFIG_STRUCT(figure_static_params, terrain_usage, animations, sounds, max_roam_length, speed_mult, meta,
  permission, is_enemy, is_soldier, is_predator, use_cart, category, max_damage, attack_value, defense_value,
  missile_defense_value, missile_attack_value, missile_delay, missile_range, corpse_time_delay, render_on_flat_tiles,
  record_path, can_cross_ferry, can_move_by_water, boards_ferry, ferry_wait_action, ferry_ride_action,
  ferry_reroute_action, docker_cart, ignored_by_enemy_missiles, no_portrait, image_directions, image_offset,
  image_shadow, flight_speed, flight_ticks, overlay, herd_size, minimap_color, ignores_roadblocks, own_height_action)

ANK_CONFIG_PROPERTY(figure_static_params, terrain_usage, max_roam_length, speed_mult, permission, is_enemy, is_soldier,
  use_cart, category, max_damage, attack_value, defense_value, missile_defense_value, missile_attack_value,
  missile_delay, missile_range, corpse_time_delay, render_on_flat_tiles, record_path, can_cross_ferry, boards_ferry,
  ignored_by_enemy_missiles, no_portrait, overlay)
