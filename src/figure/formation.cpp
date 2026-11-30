#include "formation.h"
#include "city/military.h"
#include "game/simulation.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"
#include "game/game_events.h"
#include "game/sound_effect.h"

#include "city/city.h"
#include "city/city_figures.h"
#include "core/calc.h"
#include "core/profiler.h"
#include "figure/enemy_army.h"
#include "figure/figure.h"
#include "figuretype/figure_enemy.h"
#include "figuretype/figure_soldier.h"
#include "figure/formation_enemy.h"
#include "city/city_animals.h"
#include "figure/formation_batalion.h"
#include "grid/grid.h"
#include "game/game_config.h"
#include "building/building_fort.h"
#include "scenario/distant_battle.h"
#include "scenario/invasion_auto_resolve.h"
#include "js/js_register.h"

#include <string.h>

const e_formation_layout_tokens_t ANK_CONFIG_ENUM(e_formation_layout_tokens);
formations_t g_formations;

void formations_t::clear_all() {
    for (int i = 0; i < MAX_FORMATIONS; i++) {
        memset(&formations[i], 0, sizeof(formation));
        formations[i].id = i;
        formations[i].request_event_id = -1;
    }
}

void formations_t::clear(int formation_id) {
    memset(&formations[formation_id], 0, sizeof(formation));
    formations[formation_id].id = formation_id;
    formations[formation_id].request_event_id = -1;
}

formation *formations_t::get_from_herd(int index) {
    for (auto& m : formations) {
        if (m.in_use && m.herd_point == index) {
            return &m;
        }
    }

    return &formations[0];
}

int formations_t::dispatch_batalion_to_distant_battle(formation *m) {
    m->in_distant_battle = 1;
    m->is_at_fort = 0;

    for (int fig = 0; fig < m->num_figures; fig++) {
        if (m->figures[fig] > 0) {
            figure *f = figure_get(m->figures[fig]);
            figure_soldier *s = f->dcast_soldier();
            if (s->is_alive()) {
                s->send_to_distant_battle();
            }
        }
    }

    int strength_factor;
    if (m->has_military_training) {
        strength_factor = m->figure_type == FIGURE_STANDARD_BEARER ? 3 : 2;
    } else {
        strength_factor = m->figure_type == FIGURE_STANDARD_BEARER ? 2 : 1;
    }

    return strength_factor * m->num_figures;
}

void formations_t::dispatch_batalions_to_distant_battle() {
    int num_legions = 0;
    int our_strength = 0;
    int num_soldiers = 0;
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation *m = formation_get(i);
        if (m->in_use && m->own_batalion && m->empire_service && m->num_figures > 0) {
            our_strength += dispatch_batalion_to_distant_battle(m);
            num_legions++;
            num_soldiers += m->num_figures;
        }
    }

    // Protect from overflow -> only stores 1 unsigned byte
    if (our_strength > 255) {
        our_strength = 255;
    }

    if (num_legions > 0) {
        g_distant_battle.dispatch_to_distant_battle(our_strength, num_soldiers);
    }
}

int formations_t::free_index(int start_index) const {
    for (int i = start_index; i < MAX_FORMATIONS; i++) {
        if (!formations[i].in_use) {
            return i;
        }
    }
    return 0;
}

int formations_t::create(e_figure_type figure_type, e_formation_layout layout, int orientation, tile2i tile) {
    int formation_id = free_index(10);
    if (!formation_id) {
        return 0;
    }

    formation* f = &formations[formation_id];
    f->faction_id = 0;
    f->tile = tile;
    f->destination = tile;
    f->in_use = 1;
    f->figure_type = figure_type;
    f->batalion_id = formation_id;
    f->morale = 100;
    if (layout == FORMATION_ENEMY_DOUBLE_LINE) {
        if (orientation == DIR_0_TOP_RIGHT || orientation == DIR_4_BOTTOM_LEFT) {
            f->layout = FORMATION_DOUBLE_LINE_1;
        } else {
            f->layout = FORMATION_DOUBLE_LINE_2;
        }
    } else {
        f->layout = layout;
    }
    return formation_id;
}

formation* formations_t::create_herd(e_figure_type figure_type, tile2i tile, int num_animals) {
    int formation_id = create(figure_type, FORMATION_HERD, 0, tile);
    if (!formation_id)
        return 0;

    formation* f = &formations[formation_id];
    f->is_herd = 1;
    f->wait_ticks = 24;
    f->max_figures = num_animals;

    return f;
}

int formations_t::create_enemy(e_figure_type figure_type, tile2i tile, e_formation_layout layout, int orientation,
  e_enemy_type enemy_type, e_formation_attack_type attack_type, int invasion_id, int invasion_sequence) {
    int formation_id = create(figure_type, layout, orientation, tile);
    if (!formation_id)
        return 0;

    formation* f = &formations[formation_id];
    f->attack_type = attack_type;
    f->orientation = orientation;
    f->enemy_type = enemy_type;
    f->invasion_id = invasion_id;
    f->invasion_sequence = invasion_sequence;
    f->enemy_state = {};
    f->ticks_without_target = 0;
    return formation_id;
}

formation* formations_t::get_free(int start_index) {
    int formation_id = free_index(start_index);
    return formation_get(formation_id);
}

formation* formation_get(int formation_id) {
    verify_no_crash(formation_id >= 0 && formation_id < MAX_FORMATIONS);
    if (formation_id < 0 || formation_id >= MAX_FORMATIONS) {
        return &g_formations.formations[0];
    }
    return &g_formations.formations[formation_id];
}

void formation::record_missile_attack(int from_formation_id) {
    missile_attack_timeout = 6;
    missile_attack_formation_id = from_formation_id;
}

int formations_t::grid_offset_for_invasion(int invasion_sequence) const {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        const formation* m = &formations[i];
        if (m->in_use && !m->own_batalion && !m->is_herd && m->invasion_sequence == invasion_sequence) {
            if (m->home.valid()) {
                return m->home.grid_offset();
            } else {
                return 0;
            }
        }
    }
    return 0;
}

void formations_t::kingdome_pause() {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        if (formations[i].in_use == 1 && figure_is_kingdome_army(formations[i].figure_type))
            formations[i].wait_ticks = 20;
    }
}

void formations_t::kingdome_retreat() {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        if (formations[i].in_use == 1 && figure_is_kingdome_army(formations[i].figure_type))
            formations[i].months_low_morale = 1;
    }
}

bool formation::has_low_morale() {
    return months_low_morale || months_very_low_morale;
}

void formations_t::calculate_batalion_totals() {
    num_batalions = 0;

    city_military().clear_infantry_batalions();
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation* m = formation_get(i);
        if (!m->in_use) {
            continue;
        }

        if (m->own_batalion) {
            // Heal corrupted player legions: slot reuse / old saves can leave is_herd
            // set or a HERD/enemy layout, which excludes the legion from combat and
            // spams "Unknown formation 9". A player batalion is never a herd and must
            // hold a valid player layout (COLUMN..AT_REST).
            m->is_herd = 0;
            if (m->layout >= FORMATION_ENEMY_MOB) {
                m->layout = FORMATION_DOUBLE_LINE_1;
            }
            if (m->prev.layout >= FORMATION_ENEMY_MOB) {
                m->prev.layout = FORMATION_DOUBLE_LINE_1;
            }

            num_batalions++;
            if (m->figure_type == FIGURE_STANDARD_BEARER) {
                city_military().add_infantry_batalion();
            }
        }

        if (m->missile_attack_timeout <= 0 && m->figures[0] && !m->is_herd) {
            figure* f = figure_get(m->figures[0]);
            if (f->state == FIGURE_STATE_ALIVE) {
                m->home = f->tile;
            }
        }
    }
}

int formations_t::num_forts() const {
    int total = 0;
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        if (formations[i].in_use && formations[i].own_batalion) {
            total++;
        }
    }
    return total;
}

int formations_t::max_forts() const {
    return MAX_BATALIONS + (!!game_features::gameplay_enable_extra_forts ? 4 : 0);
}

formation_id formations_t::get_battalion_id_from_index(int sequence_index) {
    int index = 1;
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        const auto& form = formations[i];
        if (form.in_use && form.own_batalion) {
            if (index++ == sequence_index) {
                return i;
            }
        }
    }
    return 0;
}

void formation::change_morale(int amount) {
    int max_morale;

    if (figure_type == FIGURE_FCHARIOTEER)
        max_morale = has_military_training ? 100 : 80;
    else if (figure_is_kingdome_army(figure_type))
        max_morale = 100;
    else if (figure_type == FIGURE_ARCHER || figure_type == FIGURE_INFANTRY)
        max_morale = has_military_training ? 80 : 60;
    else {
        switch (enemy_type) {
        case ENEMY_0_BARBARIAN:
        case ENEMY_1_ASSYRIAN:
        case ENEMY_2_CANAANITE:
        case ENEMY_3_EGYPTIAN:
        case ENEMY_4_HITTITE:
            max_morale = 80;
            break;
        case ENEMY_5_HYKSOS:
        case ENEMY_6_KUSHITE:
            max_morale = 90;
            break;
        default:
            max_morale = 70;
            break;
        }
    }
    morale = calc_bound(morale + amount, 0, max_morale);
}

void formation::update_morale_after_death() {
    g_formations.calculate_figures();
    int pct_dead = calc_percentage<int>(1, num_figures);
    int delta;
    if (pct_dead < 8)
        delta = -5;
    else if (pct_dead < 10)
        delta = -7;
    else if (pct_dead < 14)
        delta = -10;
    else if (pct_dead < 20)
        delta = -12;
    else if (pct_dead < 30)
        delta = -15;
    else {
        delta = -20;
    }
    change_morale(delta);
}

void formations_t::change_all_morale(int legion, int enemy) {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation* m = &formations[i];
        if (m->in_use && !m->is_herd) {
            if (m->own_batalion)
                m->change_morale(legion);
            else {
                m->change_morale(enemy);
            }
        }
    }
}

void formations_t::update_monthly_morale_deployed() {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation* f = &formations[i];
        if (f->in_use != 1 || f->is_herd) {
            continue;
        }

        if (f->own_batalion) {
            if (!f->is_at_fort && !f->in_distant_battle) {
                if (f->morale <= 20 && !f->months_low_morale && !f->months_very_low_morale)
                    change_all_morale(-10, 10);

                if (f->morale <= 10)
                    f->months_very_low_morale++;
                else if (f->morale <= 20)
                    f->months_low_morale++;
            }
        } else { // enemy
            if (f->morale <= 20 && !f->months_low_morale && !f->months_very_low_morale)
                change_all_morale(10, -10);

            if (f->morale <= 10)
                f->months_very_low_morale++;
            else if (f->morale <= 20)
                f->months_low_morale++;
        }
    }
}

void formations_t::update_monthly_morale_at_rest() {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation* m = &formations[i];
        if (m->in_use != 1 || m->is_herd)
            continue;

        if (m->own_batalion) {
            if (m->is_at_fort) {
                m->months_from_home = 0;
                m->months_very_low_morale = 0;
                m->months_low_morale = 0;
                m->change_morale(5);
                formation_batalion_restore_layout(m);
            } else if (!m->recent_fight) {
                m->months_from_home++;
                if (m->months_from_home > 3) {
                    if (m->months_from_home > 100)
                        m->months_from_home = 100;

                    m->change_morale(-5);
                }
            }
        } else {
            m->change_morale(0);
        }
    }
}

void formation::decrease_monthly_counters() {
    if (batalion_id > 0) {
        if (cursed_by_seth)
            cursed_by_seth--;
    }

    if (missile_fired)
        missile_fired--;

    if (missile_attack_timeout)
        missile_attack_timeout--;

    if (recent_fight)
        recent_fight--;
}

void formation::clear_monthly_counters() {
    missile_fired = 0;
    missile_attack_timeout = 0;
    recent_fight = 0;
}

void formation::set_destination_building(tile2i tile, int building_id) {
    destination = tile;
    destination_building_id = building_id;
}

svector<figure *, formation::max_figures_count> formation::valid_figures() {
    svector<figure *, max_figures_count> result;
    for (auto fid: figures) {
        if (!fid) {
            continue;
        }

        figure *f = figure_get(fid);
        if (!f->is_valid()) {
            continue;
        }

        result.push_back(f);
    }

    return result;
}

void formations_t::clear_figures() {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation* f = &formations[i];
        for (int fig = 0; fig < formation::max_figures_count; fig++) {
            f->figures[fig] = 0;
        }
        f->num_figures = 0;
        f->is_at_fort = 1;
        f->total_damage = 0;
        f->max_total_damage = 0;
    }
}

int formations_t::add_figure(int formation_id, int figure_id, int deployed, int damage, int max_damage) {
    formation* f = &formations[formation_id];
    f->num_figures++;
    f->total_damage += damage;
    f->max_total_damage += max_damage;
    if (deployed)
        f->is_at_fort = 0;

    for (int fig = 0; fig < formation::max_figures_count; fig++) {
        if (!f->figures[fig]) {
            f->figures[fig] = figure_id;
            return fig;
        }
    }

    return 0; // shouldn't happen
}

void formations_t::move_herds_away(tile2i tile) {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation* f = &formations[i];
        if (!f->in_use || !f->is_herd || f->num_figures <= 0) {
            continue;
        }

        if (calc_maximum_distance(tile, f->home) <= 6) {
            formations[i].wait_ticks = 50;
            formations[i].herd_direction = calc_general_direction(tile, f->home);
        }
    }
}

void formations_t::calculate_figures() {
    clear_figures();

    for (int i = 1; i < MAX_FIGURES; i++) {
        figure* f = figure_get(i);
        if (f->state != FIGURE_STATE_ALIVE)
            continue;

        if (f->type == FIGURE_RIOTER)
            continue;

        //const bool soldier = !!::smart_cast<figure_soldier>(f);
        if (f->formation_id == 0 /* !soldier && !f->is_enemy() && !f->is_herd() */) {
            continue;
        }
        
        const int max_damage = f->max_damage();
        int index = add_figure(f->formation_id, i, f->formation_at_rest != 1, f->damage, max_damage);
        f->index_in_formation = index;
    }

    enemy_army_totals_clear();
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation* m = formation_get(i);
        if (m->in_use && !m->is_herd) {
            if (m->batalion_id == 0) {
                continue;
            }

            if (m->own_batalion && m->num_figures > 0) {
                int was_halted = m->is_halted;
                m->is_halted = 1;
                for (int fig = 0; fig < m->num_figures; fig++) {
                    int figure_id = m->figures[fig];
                    if (figure_id && figure_get(figure_id)->direction != DIR_8_NONE)
                        m->is_halted = 0;
                }
                // OG formation.c:333: a chariot formation counts half again
                int total_strength = m->num_figures;
                if (m->figure_type == FIGURE_FCHARIOTEER)
                    total_strength += m->num_figures / 2;

                enemy_army_totals_add_batalion_formation(total_strength);
                if (m->figure_type == FIGURE_STANDARD_BEARER) {
                    if (!was_halted && m->is_halted)
                        events::emit(event_sound_effect{SOUND_EFFECT_FORMATION_SHIELD});
                }

            }

            // enemy
            if (!m->own_batalion) {
                if (m->num_figures <= 0) {
                    clear(m->id);
                } else {
                    enemy_army_totals_add_enemy_formation(m->num_figures);
                }
            }
        }
    }

    city_military().update_totals();

    // Army wiped (bribe / combat / cheat) while quick-battle pending — drop without COMPLETED.
    if (g_invasion_auto_resolve.has_pending()) {
        g_invasion_auto_resolve.sweep_vanished();
    }
}

void formations_t::update_direction(formation& form, int first_figure_direction) {
    formation* f = &form;
    if (f->unknown_fired) {
        f->unknown_fired--;
    } else if (f->missile_fired) {
        f->direction = first_figure_direction;
    } else if (f->layout == FORMATION_DOUBLE_LINE_1 || f->layout == FORMATION_SINGLE_LINE_1) {
        if (f->home.y() < f->prev.home.y())
            f->direction = DIR_0_TOP_RIGHT;
        else if (f->home.y() > f->prev.home.y())
            f->direction = DIR_4_BOTTOM_LEFT;

    } else if (f->layout == FORMATION_DOUBLE_LINE_2 || f->layout == FORMATION_SINGLE_LINE_2) {
        if (f->home.x() < f->prev.home.x())
            f->direction = DIR_6_TOP_LEFT;
        else if (f->home.x() > f->prev.home.x())
            f->direction = DIR_2_BOTTOM_RIGHT;

    } else if (f->layout == FORMATION_TORTOISE || f->layout == FORMATION_COLUMN) {
        int dx = (f->home.x() < f->prev.home.x()) ? (f->prev.home.x() - f->home.x()) : (f->home.x() - f->prev.home.x());
        int dy = (f->home.y() < f->prev.home.y()) ? (f->prev.home.y() - f->home.y()) : (f->home.y() - f->prev.home.y());
        if (dx > dy) {
            if (f->home.x() < f->prev.home.x())
                f->direction = DIR_6_TOP_LEFT;
            else if (f->home.x() > f->prev.home.x())
                f->direction = DIR_2_BOTTOM_RIGHT;

        } else {
            if (f->home.y() < f->prev.home.y())
                f->direction = DIR_0_TOP_RIGHT;
            else if (f->home.y() > f->prev.home.y())
                f->direction = DIR_4_BOTTOM_LEFT;
        }
    }
    f->prev.home = f->home;
}

void formations_t::update_directions() {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        formation* m = &formations[i];
        if (m->in_use && !m->is_herd)
            update_direction(*m, figure_get(m->figures[0])->direction);
    }
}

void formations_t::set_legion_max_figures() {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        if (formations[i].in_use && formations[i].own_batalion)
            formations[i].max_figures = 16;
    }
}

// OG runs this twice a day (tick.c: tick 5 with the deployed-morale check, tick 29 without it).
void formations_t::update_all(bool skip_morale) {
    OZZY_PROFILER_FUNCTION();

    calculate_batalion_totals();
    calculate_figures();
    update_directions();
    formation_batalion_decrease_damage();
    if (!skip_morale) {
        update_monthly_morale_deployed();
    }

    set_legion_max_figures();
    batalions_update();
    enemy_update();
    city_animals().update();
}

class formation_system : public sim_system {
public:
    const char* name() const override { return "formation"; }
    void on_reset() override {
        g_formations.clear_all();
        g_enemy_armies.clear();
    }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_formations, SIM_PHASE_TICK, [](int tick) {
                          if (tick != 5) {
                              return;
                          }
                          g_formations.update_all(false);
                      }});
        schedule.add({sim_step_formations_skip_morale, SIM_PHASE_TICK, [](int tick) {
                          if (tick != 29) {
                              return;
                          }
                          g_formations.update_all(true);
                      }});
        schedule.add(
          {sim_step_morale_at_rest, SIM_PHASE_MONTH, [](int) { g_formations.update_monthly_morale_at_rest(); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_formation_system) {
    static formation_system system;
    g_simulation.register_system(&system);
}
