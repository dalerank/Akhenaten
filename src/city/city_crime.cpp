#include "core/app_module.h"
#include "city/map_crime.h"
#include "das/das_vm.h"
#include "game/sim_schedule.h"
#include "game/simulation.h"

class crime_system : public sim_system {
public:
    const char* name() const override { return "crime"; }
    void on_reset() override {}
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_crime, SIM_PHASE_TICK, [](int) { crime().update(); }, 30});
        schedule.add({sim_step_criminals, SIM_PHASE_TICK, [](int) { das_vm().script_call("send_criminals"); }, 45});
        schedule.add({sim_step_criminals_day, SIM_PHASE_DAY, [](int) { das_vm().script_call("update_house_crime"); }});
        schedule.add(
          {sim_step_tomb_robbers_month, SIM_PHASE_MONTH_CITY, [](int) { das_vm().script_call("tomb_robbers_month"); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_crime_system) {
    static crime_system system;
    g_simulation.register_system(&system);
}
