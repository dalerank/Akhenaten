#include "city/city_plagues.h"
#include "building/building_house.h"
#include "city/city_buildings.h"
#include "game/sim_schedule.h"
#include "game/game_config.h"

#include "core/app_module.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "core/script_native.h"

city_plagues_t& city_plagues() {
    return xvalue<city_plagues_t>::ref();
}

class plagues_system : public sim_system {
public:
    const char* name() const override { return "plagues"; }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_plagues, SIM_PHASE_TICK_CITY_END, [](int) { city_plagues().decrease_countdowns(); }});
        schedule.add({sim_step_locusts_month, SIM_PHASE_MONTH,
          [](int) { das_vm().script_call("locusts_month", {bvariant(simtime().month + 1)}); }});
    }
    void on_reset() override { city_plagues().reset(); }
};

void ANK_REGISTER_APPLICATION_MODULE(register_plagues_system) {
    static plagues_system system;
    g_simulation.register_system(&system);
}

void __locust_start_plague() {
    das_vm().script_call("start_locust_plague");
}
ANK_FUNCTION(__locust_start_plague)

void city_plagues_t::reset() {
    *this = {};
}

void city_plagues_t::decrease_countdowns() {
    if (locusts_countdown > 0) {
        locusts_countdown--;
    }
    if (frogs_countdown > 0) {
        frogs_countdown--;
    }
    if (hailstorm_countdown > 0) {
        hailstorm_countdown--;
    }
}

void city_plagues_t::update_day() {
    const bool remake_disease = !!game_features::gameplay_change_remake_disease;
    buildings_house_do([remake_disease](auto house) {
        if (!house->hsize()) {
            return;
        }

        if (remake_disease && house->base.has_plague && house->base.disease_days > 0) {
            house->base.disease_days--;
            house->base.has_plague = (house->base.disease_days > 0);
        }

        auto& housed = house->runtime_data();
        if (housed.frog_infest_days > 0) {
            housed.frog_infest_days--;
        }
    });
}
