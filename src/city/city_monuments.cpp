#include "game/simulation.h"
#include "core/app_module.h"
#include "das/das_vm.h"
#include "game/sim_schedule.h"

class monuments_system : public sim_system {
public:
    const char* name() const override { return "monuments"; }
    void on_reset() override {}
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_funeral_walkers, SIM_PHASE_DAY, [](int) { das_vm().script_call("funeral_day"); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_monuments_system) {
    static monuments_system system;
    g_simulation.register_system(&system);
}
