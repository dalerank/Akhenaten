#include "scenario/mission_script.h"

#include "das/das_vm.h"

bool mission_script_t::exists(int id) {
    return das_vm().has_mission(id) || js_exists(id);
}

mission_script_t::ptr mission_script_t::find(int id) {
    if (das_vm().has_mission(id)) {
        return das_vm().mission_script(id);
    }
    auto script = std::make_shared<mission_script_t>();
    return script->read_js(id) ? script : nullptr;
}

void mission_script_t::build_events() {
    events.clear();
    enable_scenario_events = timeline.empty_event_list || !timeline.scenario_events.empty();
    for (const mission_scenario_event_t& row : timeline.scenario_events) {
        events.push_back(row.build());
    }
}
