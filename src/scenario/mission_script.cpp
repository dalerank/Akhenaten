#include "scenario/mission_script.h"

#include "core/log.h"
#include "das/das_vm.h"

#include <algorithm>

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

int mission_script_t::trade_route(const xstring& city) const {
    if (city.empty()) {
        return -1;
    }
    const auto it = std::find_if(config.cities.begin(), config.cities.end(),
      [&](const mission_city_t& row) { return row.name == city && row.route > 0; });
    if (it == config.cities.end()) {
        logs::error("[mission] an event names %s, a city without a trade route", city.c_str());
        return -1;
    }
    return it->route;
}

void mission_script_t::build_events() {
    events.clear();
    enable_scenario_events = timeline.empty_event_list || !timeline.scenario_events.empty();
    for (const mission_scenario_event_t& row : timeline.scenario_events) {
        events.push_back(row.build(trade_route(row.city)));
    }
}
