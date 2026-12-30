#include "city_festival.h"

#include "city/city_festival_chunks.h"
#include "core/app_module.h"
#include "core/tokenum.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "game/sim_schedule.h"
#include "game/simulation.h"
#include "io/chunk_serializer.h"
#include "core/config_registry.h"

using e_festival_type_tokens = token_holder<e_festival_type, FESTIVAL_NONE, FESTIVAL_MAX>;
e_festival_type_tokens ANK_CONFIG_ENUM(festival_type_tokens);

city_festival_t& city_festival() {
    return xvalue<city_festival_t>::ref();
}

class festival_system : public sim_system {
public:
    const char* name() const override { return "festival"; }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_festival, SIM_PHASE_MONTH_CITY, [](int) { das_vm().script_call("festival_month"); }});
    }
    void on_reset() override { city_festival().reset(); }
    void push_save_sections() override { g_chunk_io.push_chunk<city_festival_chunk>(city_festival_chunk::size, false); }
};

void ANK_REGISTER_APPLICATION_MODULE(register_festival_system) {
    static festival_system system;
    g_simulation.register_system(&system);
}

void city_festival_t::reset() {
    *this = {};
    months_since_festival = 1;
}
