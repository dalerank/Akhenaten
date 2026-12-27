#include "city/city_monuments.h"
#include "game/simulation.h"
#include "core/app_module.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "game/sim_schedule.h"

#include "game/game_events.h"
#include "js/js_register.h"

city_monuments_t& city_monuments() {
    return xvalue<city_monuments_t>::ref();
}

void city_monuments_t::advance_year() {
    emit(esid(__func__));
}

class monuments_system : public sim_system {
public:
    const char* name() const override { return "monuments"; }
    void on_reset() override {}
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_monuments_year, SIM_PHASE_YEAR, [](int) { city_monuments().advance_year(); }});
        schedule.add({sim_step_funeral_walkers, SIM_PHASE_DAY, [](int) { das_vm().script_call("funeral_day"); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_monuments_system) {
    static monuments_system system;
    g_simulation.register_system(&system);
}
