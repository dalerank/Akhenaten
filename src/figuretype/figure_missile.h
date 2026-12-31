#pragma once

#include "figure/figure.h"
#include "core/config_reflect.h"

struct formation;

// OG missiles.c / missiles.h combat + image constants.
struct missile_rules_t {
    int16_t max_defense = 20;
    int16_t damage_base = 30;
    int16_t facing_away_penalty = 4;
    int16_t single_line_bonus = 4;
    int16_t mop_up_penalty = 2;
};
ANK_CONFIG_STRUCT(missile_rules_t, max_defense, damage_base, facing_away_penalty, single_line_bonus, mop_up_penalty)

extern missile_rules_t missile_rules;

// Shared OG missiles.c combat helpers (arrow + bolt).
int missile_og_defense(figure *target, formation *legion, int defense);
int missile_og_damage(int attack, int defense);
figure_id attack_target_at(tile2i tile);
figure_id city_target_at(tile2i tile);

struct missile_data_t {
    int8_t attack_value;
    int8_t image_direction;
    figure_id shooter_id;

    static missile_data_t& of(figure& missile) { return *(missile_data_t*)missile.runtime_data; }
};

figure* missile_create(figure_id shooter_id, tile2i src, tile2i dst, e_figure_type type);
