#include "figure_enemy_archer.h"
#include "game/sound_effect.h"
#include "game/game_events.h"

#include "core/profiler.h"
#include "city/city.h"
#include "city/map.h"
#include "city/sound.h"
#include "figure/combat.h"
#include "figuretype/figure_missile.h"
#include "figure/formation_layout.h"
#include "figure/formation.h"
#include "scenario/invasion_auto_resolve.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "core/point.h"
#include "grid/terrain.h"
#include "core/config_registry.h"

const e_action_enemy_archer_tokens_t ANK_CONFIG_ENUM(e_action_enemy_archer_tokens)

REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_barbarian_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_assyrian_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_canaanite_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_egyptian_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_egyptian_camel)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_egyptian_mounted_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_hittite_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_hyksos_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_libian_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_nubian_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_persian_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_roman_archer)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(figure_seapeople_archer)

namespace {
// OG figure_combat_get_missile_target_for_enemy / Julius enemy_initial scan range.
constexpr int ENEMY_MISSILE_SCAN_RANGE = 10;
constexpr int ENEMY_ORDER_WAIT_TICKS = 50;
constexpr int ENEMY_SHOOT_TICKS = 100;
}

void figure_enemy_archer::on_create() {
    figure_impl::on_create();
}

void figure_enemy_archer::enemy_initial(formation *m) {
    OZZY_PROFILER_FUNCTION();

    base.map_figure_update();
    base.animctx.frame = 0;
    route_remove();
    base.wait_ticks--;
    if (base.wait_ticks <= 0) {
        // OG resets wait every decision tick while holding INITIAL.
        base.wait_ticks = ENEMY_ORDER_WAIT_TICKS;
        if (m->recent_fight) {
            // OG ATTACKING: melee chase — not a shoot state.
            advance_action(ACTION_3_ENEMY_ARCHER_ATTACKING);
        } else {
            tile2i formation_t = formation_layout_position(m->layout, base.index_in_formation);
            base.destination_tile = m->destination.shifted(formation_t);
            int dir = calc_general_direction(tile(), base.destination_tile);
            if (dir < 8) {
                advance_action(ACTION_2_ENEMY_ARCHER_MARCHING);
            }
        }
    }

    // OG: missile foot units shoot only while in INITIAL.
    base.wait_ticks_missile++;
    target_figure target;
    if (base.wait_ticks_missile > missile_delay()) {
        base.wait_ticks_missile = 0;
        target
          = figure_combat_get_missile_target_for_enemy(&base, ENEMY_MISSILE_SCAN_RANGE, city_figures().soldiers < 4);
        if (target.fid) {
            base.attack_image_offset = 1;
            base.direction = calc_missile_shooter_direction(tile(), target.tile);
        } else {
            base.attack_image_offset = 0;
        }
    }

    if (base.attack_image_offset) {
        e_figure_type missilet = missile_type();
        if (missilet == FIGURE_NONE) {
            missilet = FIGURE_SPEAR;
        }

        if (base.attack_image_offset == 1) {
            tile2i dst = target.tile;
            if (!dst.valid()) {
                map_point_get_last_result(dst);
            }
            auto *missile = figure_missile::create(id(), tile(), dst, missilet);
            if (missile) {
                figure_missile::data(*missile).missile_attack_value = missile_attack_value();
            }
            m->record_missile_fired();
        }

        base.attack_image_offset++;
        if (base.attack_image_offset > ENEMY_SHOOT_TICKS) {
            base.attack_image_offset = 0;
        }
    }
}

void figure_enemy_archer::enemy_marching(formation *m) {
    OZZY_PROFILER_FUNCTION();
    base.wait_ticks--;

    if (!silent_on_march()) {
        if (is_mounted_archer()) {
            if (city_sound().update_march_horse()) {
                events::emit(event_sound_effect{SOUND_EFFECT_HORSE_MOVING});
            }
        } else if (city_sound().update_march_enemy()) {
            events::emit(event_sound_effect{SOUND_EFFECT_MARCHING});
        }
    }

    if (base.wait_ticks <= 0) {
        base.wait_ticks = ENEMY_ORDER_WAIT_TICKS;

        tile2i formation_t = formation_layout_position(m->layout, base.index_in_formation);
        base.destination_tile = m->destination.shifted(formation_t);
        if (calc_general_direction(tile(), base.destination_tile) == DIR_FIGURE_NONE) {
            advance_action(ACTION_0_ENEMY_ARCHER_INITIAL);
            return;
        }

        set_destination(m->destination_building_id);
        route_remove();
    }

    base.move_ticks(base.speed_multiplier);
    if (direction() == DIR_FIGURE_NONE || direction() == DIR_FIGURE_REROUTE || direction() == DIR_FIGURE_CAN_NOT_REACH) {
        advance_action(ACTION_0_ENEMY_ARCHER_INITIAL);
    }
}

void figure_enemy_archer::enemy_fighting(formation *m) {
    OZZY_PROFILER_FUNCTION();

    // OG ATTACKING: chase nearest soldier — no missiles here.

    if (!m->recent_fight) {
        advance_action(ACTION_0_ENEMY_ARCHER_INITIAL);
    }

    if (!silent_on_march()) {
        if (is_mounted_archer()) {
            if (city_sound().update_march_horse()) {
                events::emit(event_sound_effect{SOUND_EFFECT_HORSE_MOVING});
            }
        } else if (city_sound().update_march_enemy()) {
            events::emit(event_sound_effect{SOUND_EFFECT_MARCHING});
        }
    }

    figure_id target_id = base.target_figure_id;
    figure *target_f = figure_get(target_id);
    if (target_id && target_f->is_dead()) {
        base.target_figure_id = 0;
        target_id = 0;
    }

    if (target_id <= 0) {
        target_id = figure_combat_get_target_for_enemy(tile());
        if (target_id) {
            figure *target = figure_get(target_id);
            base.destination_tile = target->tile;
            base.target_figure_id = target_id;
            target->targeted_by_figure_id = id();
            route_remove();
        }
    }

    if (target_id > 0) {
        base.move_ticks(base.speed_multiplier);
        if (direction() == DIR_FIGURE_NONE) {
            figure *target = figure_get(base.target_figure_id);
            base.destination_tile = target->tile;
            route_remove();
        } else if (direction() == DIR_FIGURE_REROUTE || direction() == DIR_FIGURE_CAN_NOT_REACH) {
            advance_action(ACTION_0_ENEMY_ARCHER_INITIAL);
            base.target_figure_id = 0;
        }
    } else {
        advance_action(ACTION_0_ENEMY_ARCHER_INITIAL);
        base.wait_ticks = ENEMY_ORDER_WAIT_TICKS;
    }
}

void figure_enemy_archer::leave_city() {
    base.destination_tile = city_map().exit_point;
    advance_action(ACTION_4_ENEMY_ARCHER_LEAVING);
}

void figure_enemy_archer::figure_action() {
    OZZY_PROFILER_FUNCTION();

    count_as_city_invader();
    if (invasion_auto_resolve_figure_immune(&base)) {
        base.map_figure_update();
        return;
    }

    // OG enemy_begin(drowns): foot missile / mounted archer drown; camel does not.
    if (drowns_on_floodplain()
        && map_terrain_is(tile(), TERRAIN_WATER)
        && map_terrain_is(tile(), TERRAIN_FLOODPLAIN)) {
        poof();
        return;
    }

    base.speed_multiplier = enemy_speed_multiplier();
    formation* m = formations().get(base.formation_id);

    base.set_flag(e_figure_flag_inattack, false);
    base.terrain_usage = TERRAIN_USAGE_ENEMY;

    if (fight_opponent()) {
        return;
    }

    switch (action_state()) {
    case FIGURE_ACTION_148_FLEEING:
        base.destination_tile = base.source_tile;
        base.move_ticks(base.speed_multiplier);
        if (direction() == DIR_FIGURE_NONE || direction() == DIR_FIGURE_REROUTE || direction() == DIR_FIGURE_CAN_NOT_REACH) {
            poof();
        }
        break;

    case ACTION_0_ENEMY_ARCHER_INITIAL:
        enemy_initial(m);
        break;

    case ACTION_1_ENEMY_ARCHER_WAITING:
        base.map_figure_update();
        break;

    case ACTION_2_ENEMY_ARCHER_MARCHING:
        enemy_marching(m);
        break;

    case ACTION_3_ENEMY_ARCHER_ATTACKING:
        enemy_fighting(m);
        break;

    case ACTION_4_ENEMY_ARCHER_LEAVING:
        enemy_leaving();
        break;

    default:
        advance_action(ACTION_0_ENEMY_ARCHER_INITIAL);
        break;
    }
}

void figure_enemy_archer::update_animation() {
    xstring animkey = animkeys().walk;
    if (action_state() == FIGURE_ACTION_149_CORPSE) {
        animkey = animkeys().death;
    } else if (action_state() == ACTION_0_ENEMY_ARCHER_INITIAL && base.attack_image_offset) {
        animkey = animkeys().bow_attack;
        if (anim(animkey).max_frames <= 0) {
            animkey = animkeys().attack;
        }
    } else if (action_state() == ACTION_3_ENEMY_ARCHER_ATTACKING) {
        animkey = animkeys().attack;
        if (anim(animkey).max_frames <= 0) {
            animkey = animkeys().bow_attack;
        }
    }

    image_set_animation(animkey);
}
