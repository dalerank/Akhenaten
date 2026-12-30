#include "city/city_victory.h"

#include "city/city_population.h"
#include "core/app_module.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "game/sim_schedule.h"
#include "game/simulation.h"
#include "game/script_event.h"
#include "scenario/scenario.h"

#include <algorithm>

city_victory_t& city_victory() {
    return xvalue<city_victory_t>::ref();
}

class victory_system : public sim_system {
public:
    const char* name() const override { return "victory"; }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_victory, SIM_PHASE_DAY, [](int) { city_victory().victory_check(); }});
    }
    void on_reset() override { city_victory().reset(); }
};

void ANK_REGISTER_APPLICATION_MODULE(register_victory_system) {
    static victory_system system;
    g_simulation.register_system(&system);
}

void city_victory_t::reset() {
    state = e_victory_state_none;
    force_win = false;
    force_lost = false;
    lost_by_population = false;
    lost_can_replay = false;
    script_goals.clear();
}

void city_victory_t::set_script_goal(const xstring& name, bool met) {
    for (script_goal_t& goal : script_goals) {
        if (goal.name == name) {
            goal.met = met;
            return;
        }
    }
    script_goals.push_back({name, met});
}

bool city_victory_t::script_goals_met() const {
    return std::all_of(script_goals.begin(), script_goals.end(), [](const script_goal_t& goal) { return goal.met; });
}

void city_victory_t::victory_check() {
    if (!scenario().is_open_play) {
        const bvariant_map args{{"population", city_population().current}};
        script_game_event("event_update_victory_state", args);
    }
    das_vm().script_call("victory_check");
}
