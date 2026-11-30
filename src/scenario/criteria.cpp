#include "criteria.h"

#include "js/js_game.h"
#include "js/js_global_object.h"
#include "scenario/scenario.h"

void ank_global_obj_bind_field(js_State *J, js_StringNode name, win_criteria_t *ptr) {
    J->newobject();
    ank_global_obj_bind_field(J, js_intern("enabled"), &ptr->enabled);
    ank_global_obj_bind_field(J, js_intern("goal"), &ptr->goal);
    js_setproperty(J, -2, name);
}

void ank_global_obj_bind_field(js_State *J, js_StringNode name, scenario_win_criteria_time_t *ptr) {
    J->newobject();
    ank_global_obj_bind_field(J, js_intern("enabled"), &ptr->enabled);
    ank_global_obj_bind_field(J, js_intern("years"), &ptr->years);
    js_setproperty(J, -2, name);
}

ANK_GLOBAL_OBJECT(g_scenario.win_criteria, __win_criteria,
    population,
    culture,
    prosperity,
    monuments,
    kingdom,
    housing_count,
    housing_level,
    next_mission,
    time_limit,
    survival_time
    );

scenario_criteria_t& scenario_criteria() {
    static scenario_criteria_t instance;
    return instance;
}

int scenario_criteria_t::milestone_year(int percentage) const {
    switch (percentage) {
    case 25:
        return g_scenario.start_year + g_scenario.win_criteria.milestone25_year;
    case 50:
        return g_scenario.start_year + g_scenario.win_criteria.milestone50_year;
    case 75:
        return g_scenario.start_year + g_scenario.win_criteria.milestone75_year;
    default:
        return 0;
    }
}

void scenario_criteria_t::init_max_year() {
    const auto& criteria = g_scenario.win_criteria;
    if (criteria.time_limit.enabled) {
        _max_game_year = g_scenario.start_year + criteria.time_limit.years;
    } else if (criteria.survival_time.enabled) {
        _max_game_year = g_scenario.start_year + criteria.survival_time.years;
    } else {
        _max_game_year = 1000000 + g_scenario.start_year;
    }
}
