#include "city_kingdome_relations.h"
#include "game/simulation.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"
#include "city/city_kingdome_relations_chunks.h"
#include "city/city_figures.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "io/chunk_serializer.h"

#include "city/city.h"
#include "core/calc.h"
#include "game/game_events.h"
#include "city/city_message.h"
#include "core/profiler.h"
#include "figure/formation.h"
#include "scenario/scenario_invasion.h"
#include "scenario/scenario.h"
#include "game/session.h"

#include <algorithm>

city_kingdome_t& city_kingdome() {
    return xvalue<city_kingdome_t>::ref();
}

void city_kingdome_t::load_scenario(int rank, int load_type) {
    rating = scenario().starting_kingdom();
    personal_savings = 0;
    const bool custom_scenario = (scenario().mode() != e_scenario_normal);

    if (custom_scenario) {
        personal_savings = 0;
        player_rank = (int8_t)scenario().player_rank;
    } else if (load_type == e_session_mission) {
        // player_rank already set from mission JS in load_metadata.
        // Accept override only for a valid salary rank (0..10) — never scenario_id.
        if (rank >= 0 && rank <= 10) {
            player_rank = (int8_t)rank;
        }
        personal_savings = campaign_carry_personal_savings;
    } else if (rank >= 0 && rank <= 10) {
        player_rank = (int8_t)rank;
    }

    const int rank_index = std::clamp((int)player_rank, 0, 10);
    salary_rank = (uint8_t)rank_index;
    salary_amount = (uint8_t)das_vm().script_call("rank_salary", {bvariant((int32_t)rank_index)}).as_int32();
}

void city_kingdome_t::process_invasion() {
    if (city_figures().kingdome_soldiers) {
        // cheated (console force_attack): skip duration/pause/retreat only —
        // do NOT fall through to wipe or Caesar countdown while troops remain.
        if (!invasion.cheated) {
            invasion.duration_day_countdown--;
            // Caesar wrath only: favour/scenario waves must not auto-pause/retreat at KR≥22
            // (Heh/Bubastis favour triggers at KR<30 — otherwise the army flees on day one).
            if (!invasion.favour_only) {
                if (rating >= 35 && invasion.duration_day_countdown < 176)
                    formations().kingdome_pause();
                else if (rating >= 22) {
                    if (invasion.duration_day_countdown > 0) {
                        formations().kingdome_retreat();
                        if (!invasion.retreat_message_shown) {
                            invasion.retreat_message_shown = 1;
                            messages::popup("message_attack_called_off", 0, 0);
                        }
                    } else if (invasion.duration_day_countdown == 0)
                        messages::popup("message_wrath_of_the_emperor", 0, 0); // a year has passed (11 months), siege goes on
                }
            }
        }
    } else if (invasion.soldiers_killed && invasion.soldiers_killed >= invasion.size) {
        finish_army_defeated();
    } else if (invasion.favour_only && invasion.size > 0) {
        // Active favour/scenario bookkeeping with no counted soldiers yet.
        // duration == 192: just spawned / not yet in kingdome_soldiers (same-day gap) /
        // embarked sea troops still invisible — must not start a wrath countdown.
        // duration != 192: army left the map without a full kill wipe — clear slot.
        // Use != 192 (not < 192): duration may go negative; field is saved as UINT16.
        if (invasion.duration_day_countdown != 192) {
            invasion.size = 0;
            invasion.soldiers_killed = 0;
            invasion.duration_day_countdown = 0;
            invasion.favour_only = 0;
            invasion.cheated = 0;
        }
    } else if (invasion.days_until_invasion != 0) {
        // Drop Caesar-3 auto-wrath countdown. Pharaoh sends a low-KR army only via
        // favour events (update_kingdom_favour) / map KNGDOME events (Men-nefer has neither).
        invasion.days_until_invasion = 0;
        invasion.warnings_given = 0;
    }
}

void city_kingdome_t::update() {
    OZZY_PROFILER_FUNCTION();
    das_vm().script_call("kingdom_rescue_loan");
    scenario().events.update_kingdom_favour();
    process_invasion();
    events::emit(event_kingdome_update_gifts{(int)personal_savings});
}

void city_kingdome_t::mark_soldier_killed() {
    invasion.soldiers_killed++;
}

void city_kingdome_t::finish_army_defeated() {
    // Player wiped the kingdom army (kills >= size). Favour waves skip Caesar respect.
    invasion.size = 0;
    invasion.soldiers_killed = 0;
    invasion.duration_day_countdown = 0;
    invasion.cheated = 0;
    if (invasion.favour_only) {
        invasion.favour_only = 0;
        return;
    }
    if (rating < 35) {
        change(10);
        if (invasion.count < 2)
            messages::popup("MESSAGE_CAESAR_RESPECT_1", 0, 0);
        else if (invasion.count < 3)
            messages::popup("MESSAGE_CAESAR_RESPECT_2", 0, 0);
        else {
            messages::popup("MESSAGE_CAESAR_RESPECT_3", 0, 0);
        }
    }
}

void city_kingdome_t::begin_invasion(int size, bool cheated) {
    // Live kingdom troops already on the map: grow kill tally, do not replace size
    // (force_attack / overlapping wrath would otherwise finish early while ghosts remain).
    if (invasion.size > 0 && city_figures().kingdome_soldiers > 0) {
        invasion.size += size;
        invasion.favour_only = 0;
        invasion.cheated = cheated ? 1 : 0;
        invasion.count++;
        invasion.days_until_invasion = 0;
        invasion.retreat_message_shown = 0;
        return;
    }

    // Pending wipe from the previous army: award respect before overwriting.
    if (!invasion.favour_only && invasion.soldiers_killed && invasion.soldiers_killed >= invasion.size
        && invasion.size > 0) {
        finish_army_defeated();
    }

    invasion.favour_only = 0;
    invasion.cheated = cheated ? 1 : 0;
    invasion.count++;
    invasion.days_until_invasion = 0;
    invasion.duration_day_countdown = 192;
    invasion.retreat_message_shown = 0;
    invasion.size = size;
    invasion.soldiers_killed = 0;
}

void city_kingdome_t::begin_favour_army(int size) {
    // Kill tally + duration only — leave Caesar wrath countdown and invasion.count alone.
    // Pause/retreat stay Caesar-only (!favour_only in process_invasion).
    //
    // Accumulate onto an army that is still on the map. Require kingdome_soldiers>0 —
    // otherwise a same-day gap after wipe (kills tallied, process_invasion not yet run)
    // would grow size onto a dead slot. Always mark favour_only: a favour wave joining
    // an active Caesar army must not pick up pause/retreat or Caesar respect on wipe.
    if (invasion.size > 0 && city_figures().kingdome_soldiers > 0) {
        invasion.size += size;
        invasion.favour_only = 1;
        return;
    }

    // Pending Caesar wipe (no soldiers left): award respect before favour overwrites.
    if (!invasion.favour_only && invasion.soldiers_killed && invasion.soldiers_killed >= invasion.size
        && invasion.size > 0) {
        finish_army_defeated();
    }

    invasion.cheated = 0;
    invasion.favour_only = 1;
    invasion.duration_day_countdown = 192;
    invasion.retreat_message_shown = 0;
    invasion.size = size;
    invasion.soldiers_killed = 0;
}

bool city_kingdome_t::force_attack(int size) {
    if (invasions().start_from_kingdome(size)) {
        begin_invasion(size, true);
        return true;
    }
    return false;
}

void city_kingdome_t::reduce_missed_request(int penalty) {
    change(-penalty);
    kingdom_ignored_request_penalty = penalty;
}

void city_kingdome_t::increase_success_request(int value) {
    change(value);
}

void city_kingdome_t::reduce_god_wrath(int value) {
    change(-value);
}

void city_kingdome_t::increase_blessing_god(int value) {
    change(value);
}

void city_kingdome_t::change(int amount) {
    rating = calc_bound(rating + amount, 0, rating_cap);
}

void city_kingdome_t::lose_savings(int amount) {
    personal_savings = std::max(0, personal_savings - amount);
}

void city_kingdome_t::on_post_load() {
    if (rating_cap == 0) {
        rating_cap = 100;
    }
}

void city_kingdome_t::reset() {
    *this = {};
    rating_cap = 100;
}

class kingdome_relations_system : public sim_system {
public:
    const char* name() const override { return "kingdome_relations"; }
    void on_reset() override { city_kingdome().reset(); }
    void push_save_sections() override { g_chunk_io.push_chunk<city_kingdome_chunk>(city_kingdome_chunk::size, false); }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_kingdome, SIM_PHASE_TICK, [](int) { city_kingdome().update(); }, 4});
        schedule.add(
          {sim_step_kingdome_month, SIM_PHASE_MONTH_CITY, [](int) { das_vm().script_call("kingdom_month"); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_kingdome_relations_system) {
    static kingdome_relations_system system;
    g_simulation.register_system(&system);
}
