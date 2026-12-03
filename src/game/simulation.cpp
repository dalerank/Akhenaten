#include "game/simulation.h"

#include "city/ratings.h"
#include "core/archive.h"
#include "core/core.h"
#include "core/profiler.h"

#include <algorithm>
#include <cstring>

void simulation_t::register_system(sim_system* system) {
    systems.push_back(system);
    system->register_steps(schedule);
    std::sort(systems.begin(), systems.end(),
      [](const sim_system* a, const sim_system* b) { return strcmp(a->name(), b->name()) < 0; });
}

sim_system* simulation_t::find_system(const char* name) const {
    for (sim_system* system : systems) {
        if (strcmp(system->name(), name) == 0) {
            return system;
        }
    }
    return nullptr;
}

void simulation_t::reset_systems() const {
    for (sim_system* system : systems) {
        system->on_reset();
    }
}

void simulation_t::run_load(e_load_phase phase) const {
    for (sim_system* system : systems) {
        system->on_load(phase);
    }
}

void simulation_t::reload_config() const {
    for (sim_system* system : systems) {
        system->on_reload_config();
    }
}

ANK_DECLARE_CONFIG_ITERATOR(config_reload_systems);
void config_reload_systems() {
    g_simulation.reload_config();
}

void simulation_t::push_save_sections() const {
    for (sim_system* system : systems) {
        system->push_save_sections();
    }
}

void simulation_t::update_tick(int simtick) {
    schedule.run(SIM_PHASE_TICK_BEGIN, simtick);
    schedule.run(SIM_PHASE_TICK, simtick);
    schedule.run(SIM_PHASE_TICK_CITY_END, simtick);

    if (simtime.advance_tick()) {
        advance_day();
    }

    schedule.run(SIM_PHASE_TICK_END, simtick);
}

void simulation_t::advance_year() {
    schedule.run(SIM_PHASE_YEAR, simtime.tick);
}

void simulation_t::advance_week() {
    schedule.run(SIM_PHASE_WEEK, simtime.tick);
}

void simulation_t::advance_month() {
    schedule.run(SIM_PHASE_MONTH_CITY, simtime.tick);
    schedule.run(SIM_PHASE_MONTH, simtime.tick);

    // OG advance_month: the yearly update recomputes the ratings, so December does not also run the monthly one.
    if (simtime.advance_month()) {
        advance_year();
    } else {
        city_ratings().update(/*yearly_update*/ false);
    }

    schedule.run(SIM_PHASE_MONTH_END, simtime.tick);
}

void simulation_t::advance_day() {
    OZZY_PROFILER_FUNCTION();
    day_result dr = simtime.advance_day();
    if (dr.month_advanced) {
        advance_month();
    }

    if (dr.week_advanced) {
        advance_week();
    }

    schedule.run(SIM_PHASE_DAY, simtime.tick);
}
