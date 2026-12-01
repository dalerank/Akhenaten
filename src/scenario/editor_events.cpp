#include "editor.h"

#include "scenario/scenario.h"

int scenario_editor_t::earthquake_severity() const {
    return scenario().earthquake.severity;
}

int scenario_editor_t::earthquake_year() const {
    return scenario().earthquake.year;
}

void scenario_editor_t::earthquake_cycle_severity() {
    scenario().earthquake.severity++;
    if (scenario().earthquake.severity > EARTHQUAKE_LARGE)
        scenario().earthquake.severity = EARTHQUAKE_NONE;

    scenario().is_saved = 0;
}

void scenario_editor_t::earthquake_set_year(int year) {
    scenario().earthquake.year = year;
    scenario().is_saved = 0;
}

int scenario_editor_t::gladiator_revolt_enabled() const {
    return scenario().gladiator_revolt.enabled;
}

int scenario_editor_t::gladiator_revolt_year() const {
    return scenario().gladiator_revolt.year;
}

void scenario_editor_t::gladiator_revolt_toggle_enabled() {
    scenario().gladiator_revolt.enabled = !scenario().gladiator_revolt.enabled;
    scenario().is_saved = 0;
}

void scenario_editor_t::gladiator_revolt_set_year(int year) {
    scenario().gladiator_revolt.year = year;
    scenario().is_saved = 0;
}

int scenario_editor_t::sea_trade_problem_enabled() const {
    return scenario().random_events.sea_trade_problem;
}

void scenario_editor_t::sea_trade_problem_toggle_enabled() {
    scenario().random_events.sea_trade_problem = !scenario().random_events.sea_trade_problem;
    scenario().is_saved = 0;
}

int scenario_editor_t::land_trade_problem_enabled() const {
    return scenario().random_events.land_trade_problem;
}

void scenario_editor_t::land_trade_problem_toggle_enabled() {
    scenario().random_events.land_trade_problem = !scenario().random_events.land_trade_problem;
    scenario().is_saved = 0;
}

int scenario_editor_t::raise_wages_enabled() const {
    return scenario().random_events.raise_wages;
}

void scenario_editor_t::raise_wages_toggle_enabled() {
    scenario().random_events.raise_wages = !scenario().random_events.raise_wages;
    scenario().is_saved = 0;
}

int scenario_editor_t::lower_wages_enabled() const {
    return scenario().random_events.lower_wages;
}

void scenario_editor_t::lower_wages_toggle_enabled() {
    scenario().random_events.lower_wages = !scenario().random_events.lower_wages;
    scenario().is_saved = 0;
}

int scenario_editor_t::contaminated_water_enabled() const {
    return scenario().random_events.contaminated_water;
}

void scenario_editor_t::contaminated_water_toggle_enabled() {
    scenario().random_events.contaminated_water = !scenario().random_events.contaminated_water;
    scenario().is_saved = 0;
}

int scenario_editor_t::iron_mine_collapse_enabled() const {
    return scenario().random_events.copper_mine_collapsed;
}

void scenario_editor_t::iron_mine_collapse_toggle_enabled() {
    scenario().random_events.copper_mine_collapsed = !scenario().random_events.copper_mine_collapsed;
    scenario().is_saved = 0;
}

int scenario_editor_t::clay_pit_flooded_enabled() const {
    return scenario().random_events.clay_pit_flooded;
}

void scenario_editor_t::clay_pit_flooded_toggle_enabled() {
    scenario().random_events.clay_pit_flooded = !scenario().random_events.clay_pit_flooded;
    scenario().is_saved = 0;
}
