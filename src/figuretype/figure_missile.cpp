#include "figure_missile.h"

#include "grid/figure.h"
#include "city/city_figures.h"
#include "das/das_vm.h"
#include "figure/combat.h"
#include "figure/formation.h"
#include "figuretype/figure_enemy_archer.h"
#include "figuretype/figure_enemy_spearman.h"
#include "figuretype/figure_war_ship.h"
#include "core/calc.h"
#include "core/config_registry.h"

missile_rules_t DAS_CONFIG_TABLE(missile_rules);

constexpr int spear_image_directions = 32;

figure* missile_create(figure_id fid, tile2i src, tile2i dst, e_figure_type type) {
    figure* missile = figure_create(type, src, DIR_0_TOP_RIGHT);
    if (!missile->id) {
        return nullptr;
    }

    if (figure* sound_shooter = figure_get(fid)) {
        sound_shooter->play_hit_sound();
    }
    missile->set_home(0);
    missile->missile_damage = (type == FIGURE_BOLT ? 60 : 10);
    missile->destination_tile = dst;
    missile->set_cross_country_direction(missile->cc_coords.x, missile->cc_coords.y, 15 * dst.x(), 15 * dst.y(), 1);
    if (missile->params().image_directions == spear_image_directions) {
        missile->direction = calc_missile_angle(src, dst);
    }
    // on_create ran inside figure_create before shooter_id existed — set then refresh.
    auto& d = missile_data_t::of(*missile);
    d.shooter_id = fid;
    // OG arrow/bolt/spear: figure_properties[type].missile_attack (spear ships use shooter type at hit).
    int attack = figure_static_params::get(type).missile_attack_value;
    if (attack <= 0) {
        attack = 10;
    }
    if (type != FIGURE_ARROW && type != FIGURE_BOLT && type != FIGURE_SPEAR) {
        if (figure* shooter = figure_get(fid)) {
            if (auto archer = smart_cast<figure_enemy_archer>(shooter)) {
                attack = archer->missile_attack_value();
            } else if (auto spearman = smart_cast<figure_enemy_spearman>(shooter)) {
                attack = spearman->missile_attack_value();
            } else if (auto warship = smart_cast<figure_warship>(shooter)) {
                attack = warship->missile_attack_value();
            } else if (shooter->is_soldier()) {
                int value = figure_static_params::get(shooter->type).missile_attack_value;
                attack = value > 0 ? value : shooter->attack_value();
            }
        }
    }
    d.attack_value = attack;

    return missile;
}

// OG map_figure_find_target / is_attack_target (military.c figure_javelin_action).
static bool is_attack_target(const figure* f) {
    // Poof sets FIGURE_STATE_DEAD before the figure leaves the tile map.
    if (!f || f->state != FIGURE_STATE_ALIVE || f->action_state == FIGURE_ACTION_149_CORPSE) {
        return false;
    }
    if (f->is_enemy()) {
        return true;
    }
    switch (f->type) {
    case FIGURE_INDIGENOUS_NATIVE:
        return f->action_state == ACTION_11_NATIVE_ATTACKING;
    case FIGURE_CROCODILE:
    case FIGURE_HYENA:
    case FIGURE_HIPPO:
    case FIGURE_ASP:
    case FIGURE_LION:
    case FIGURE_SCORPION:
    case FIGURE_MUMMY:
        return true;
    default:
        return false;
    }
}

figure_id attack_target_at(tile2i tile) {
    int fid = map_figure_id_get(tile);
    while (fid > 0) {
        figure* f = figure_get(fid);
        if (!f) {
            break;
        }
        if (is_attack_target(f)) {
            return fid;
        }
        if (fid == f->next_figure) {
            break;
        }
        fid = f->next_figure;
    }
    return 0;
}

// OG missile_hit_target: first non-corpse figure on tile in the citizen/ship band.
figure_id city_target_at(tile2i tile) {
    int fid = map_figure_id_get(tile);
    while (fid > 0) {
        figure *f = figure_get(fid);
        if (!f) {
            break;
        }
        const e_figure_type type = f->type;
        if (f->action_state != FIGURE_ACTION_149_CORPSE
            && type != FIGURE_NONE
            && type != FIGURE_EXPLOSION
            && type != FIGURE_STANDARD_BEARER
            && type != FIGURE_MAP_FLAG
            && type != FIGURE_FLOTSAM
            && (type < FIGURE_INDIGENOUS_NATIVE || type >= FIGURE_TRANSPORT_SHIP)
            && type <= FIGURE_WARSHIP) {
            return fid;
        }
        if (fid == f->next_figure) {
            break;
        }
        fid = f->next_figure;
    }
    return 0;
}

int missile_og_defense(figure *target, formation *legion, int defense) {
    const auto &r = missile_rules;
    if (defense >= r.max_defense) {
        defense = r.max_defense;
    }
    if (legion && legion->is_halted) {
        const e_figure_type ltype = legion->figure_type;
        if (ltype >= FIGURE_ARCHER && ltype <= FIGURE_INFANTRY) {
            if (!attack_is_same_direction(target->attack_direction, legion->direction)) {
                defense -= r.facing_away_penalty;
            } else if (legion->layout >= FORMATION_SINGLE_LINE_1 && legion->layout <= FORMATION_SINGLE_LINE_2) {
                defense += r.single_line_bonus;
            } else if (legion->layout == FORMATION_MOP_UP) {
                defense -= r.mop_up_penalty;
            }
        } else if (ltype == FIGURE_FCHARIOTEER) {
            if (!attack_is_same_direction(target->attack_direction, legion->direction)) {
                defense -= r.facing_away_penalty;
            } else if (legion->layout == FORMATION_MOP_UP) {
                defense -= r.mop_up_penalty;
            }
        }
    }
    if (defense < 0) {
        defense = 0;
    }
    if (defense > r.max_defense) {
        defense = r.max_defense;
    }
    return defense;
}

int missile_og_damage(int attack, int defense) {
    if (attack == 0) {
        return 0;
    }
    const auto &r = missile_rules;
    const int damage = ((r.damage_base - defense) / r.max_defense) * attack;
    return damage < 0 ? 0 : damage;
}
