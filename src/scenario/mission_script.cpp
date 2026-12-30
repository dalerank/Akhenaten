#include "scenario/mission_script.h"

#include "core/log.h"
#include "core/script_native.h"
#include "das/das_vm.h"
#include "empire/empire.h"

#include <algorithm>

bool mission_script_t::exists(int id) {
    return das_vm().has_mission(id);
}

bool __mission_exists(int id) {
    return mission_script_t::exists(id);
}
ANK_FUNCTION(__mission_exists)

mission_script_t::ptr mission_script_t::find(int id) {
    return das_vm().has_mission(id) ? das_vm().mission_script(id) : nullptr;
}

const mission_city_t* mission_script_t::find_city(const xstring& name) const {
    const auto it = std::find_if(config.cities.begin(), config.cities.end(),
      [&](const mission_city_t& row) { return row.name == name; });
    if (it == config.cities.end()) {
        logs::error("[mission] an event names %s, a city that is not on the map", name.c_str());
        return nullptr;
    }
    return &*it;
}

void mission_script_t::set_city(event_ph_t& event, const xstring& name) const {
    const mission_city_t* city = find_city(name);
    if (!city) {
        return;
    }
    if (city->route > 0) {
        event.location_fields = {(int16_t)city->route, (int16_t)city->route, -1, -1};
    } else {
        event.city_id = (int8_t)empire().find_city_name_id(name.c_str());
    }
}

void mission_script_t::set_cities(event_ph_t& event, const mission_scenario_event_t& row) const {
    const int count = (int)row.cities.size();
    int first = -1;
    bool in_order = true;
    for (int i = 0; i < count; i++) {
        const mission_city_t* city = row.cities[i].empty() ? nullptr : find_city(row.cities[i]);
        if (city) {
            in_order = in_order && city->route >= i && (first < 0 || first == city->route - i);
            first = city->route - i;
        }
    }
    in_order = in_order && first >= 0
               && std::none_of(config.cities.begin(), config.cities.end(), [&](const mission_city_t& city) {
                      const int index = city.route - first;
                      return index >= 0 && index < count && row.cities[index].empty();
                  });
    if (!in_order) {
        logs::error("[mission] the cities of event %d are not one trade route after the other", event.event_id);
        return;
    }
    event.location_fields = {-1, -1, (int16_t)first, (int16_t)(first + count)};
}

void mission_script_t::build_events() {
    events.clear();
    enable_scenario_events = timeline.empty_event_list || !timeline.scenario_events.empty();
    for (const mission_scenario_event_t& row : timeline.scenario_events) {
        event_ph_t event = row.build();
        event.event_id = (int16_t)events.size();
        if (row.lacks_amount()) {
            logs::error("[mission] event %d has neither amount nor amount_range", event.event_id);
        }
        if (!row.cities.empty()) {
            set_cities(event, row);
        } else if (!row.city.empty()) {
            set_city(event, row.city);
        }
        events.push_back(event);
    }
}
