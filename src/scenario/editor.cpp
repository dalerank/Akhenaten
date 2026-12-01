#include "editor.h"

#include "core/string.h"
#include "grid/grid.h"
#include "game/localization.h"
#include "scenario/scenario.h"

#include <string.h>

scenario_editor_t& scenario_editor() {
    static scenario_editor_t instance;
    return instance;
}

static const struct {
    int width;
    int height;
} MAP_SIZES[] = {{40, 40}, {60, 60}, {80, 80}, {100, 100}, {120, 120}, {160, 160}};

// static void init_point(map_point *point) {
//     point->x = -1;
//     point->y = -1;
// }

void scenario_editor_t::create(int map_size) {
    // memset(&scenario(), 0, sizeof(scenario()));

    scenario().map.width = MAP_SIZES[map_size].width;
    scenario().map.height = MAP_SIZES[map_size].height;
    scenario().map.border_size = GRID_LENGTH - scenario().map.width;
    scenario().map.start_offset
      = (GRID_LENGTH - scenario().map.height) / 2 * GRID_LENGTH + (GRID_LENGTH - scenario().map.width) / 2;

    scenario().subtitle = localization().get_string(44, 37);
    scenario().brief_description = localization().get_string(44, 38);

    scenario().finance.initial_funds = 1000;
    scenario().finance.rescue_loan = 500;
    scenario().debt_interest_rate = 10;
    scenario().start_year = -500;

    scenario().win_criteria.milestone25_year = 10;
    scenario().win_criteria.milestone50_year = 20;
    scenario().win_criteria.milestone75_year = 30;

    // 114
    for (int i = 0; i < BUILDING_MAX; i++) {
        scenario().allowed_buildings[i] = 1;
    }

    scenario().kingdom_supplies_grain = 0;

    scenario().win_criteria.culture.goal = 10;
    scenario().win_criteria.culture.enabled = 1;
    scenario().win_criteria.prosperity.goal = 10;
    scenario().win_criteria.prosperity.enabled = 1;
    scenario().win_criteria.monuments.goal = 10;
    scenario().win_criteria.monuments.enabled = 1;
    scenario().win_criteria.kingdom.goal = 10;
    scenario().win_criteria.kingdom.enabled = 1;
    scenario().win_criteria.population.goal = 0;
    scenario().win_criteria.population.enabled = 0;

    scenario().win_criteria.time_limit.years = 0;
    scenario().win_criteria.time_limit.enabled = 0;
    scenario().win_criteria.survival_time.years = 0;
    scenario().win_criteria.survival_time.enabled = 0;

    scenario().earthquake.severity = 0;
    scenario().earthquake.year = 0;

    scenario().earthquake_point.set(-1);
    scenario().map.entry_point.set(-1);
    scenario().map.exit_point.set(-1);
    scenario().map.river_entry_point.set(-1);
    scenario().map.river_exit_point.set(-1);

    scenario().invasion_points_land.assign(MAX_INVASION_POINTS_LAND, tile2i::invalid);
    scenario().invasion_points_sea.assign(MAX_INVASION_POINTS_SEA, tile2i::invalid);

    scenario().fishing_points.assign(MAX_FISH_POINTS, tile2i::invalid);
    scenario().herd_points_predator.assign(MAX_PREDATOR_HERD_POINTS, herd_point_t{});
    scenario().herd_points_prey.assign(MAX_PREY_HERD_POINTS, herd_point_t{});

    scenario().events.clear_for_editor();

    for (int i = 0; i < MAX_INVASIONS; i++) {
        scenario().invasions[i].from = 8;
    }

    scenario().is_saved = 1;
}

void scenario_editor_t::set_native_images(int image_hut, int image_meeting, int image_crops) {
    scenario().native_images.hut = image_hut;
    scenario().native_images.meeting = image_meeting;
    scenario().native_images.crops = image_crops;
}

void scenario_editor_t::request_get(int index, editor_request* request) {
    scenario().events.editor_request_get(index, request);
}

void scenario_editor_t::request_delete(int index) {
    scenario().events.editor_request_delete(index);
    scenario().is_saved = 0;
}

void scenario_editor_t::request_save(int index, editor_request* request) {
    scenario().events.editor_request_save(index, request);
    scenario().is_saved = 0;
}

void scenario_editor_t::invasion_get(int index, editor_invasion* invasion) {
    invasion->year = scenario().invasions[index].year;
    invasion->type = scenario().invasions[index].type;
    invasion->amount = scenario().invasions[index].amount;
    invasion->from = scenario().invasions[index].from;
    invasion->attack_type = scenario().invasions[index].attack_type;
}

static void sort_invasions(void) {
    for (int i = 0; i < MAX_INVASIONS; i++) {
        for (int j = MAX_INVASIONS - 1; j > 0; j--) {
            invasion_t* current = &scenario().invasions[j];
            invasion_t* prev = &scenario().invasions[j - 1];
            if (current->type && (!prev->type || prev->year > current->year)) {
                invasion_t tmp = *current;
                *current = *prev;
                *prev = tmp;
            }
        }
    }
}

void scenario_editor_t::invasion_delete(int index) {
    scenario().invasions[index].year = 0;
    scenario().invasions[index].amount = 0;
    scenario().invasions[index].type = 0;
    scenario().invasions[index].from = 8;
    scenario().invasions[index].attack_type = FORMATION_ATTACK_FOOD_CHAIN;
    sort_invasions();
    scenario().is_saved = 0;
}

void scenario_editor_t::invasion_save(int index, editor_invasion* invasion) {
    scenario().invasions[index].year = invasion->type ? invasion->year : 0;
    scenario().invasions[index].amount = invasion->type ? invasion->amount : 0;
    scenario().invasions[index].type = invasion->type;
    scenario().invasions[index].from = invasion->from;
    scenario().invasions[index].attack_type = invasion->attack_type;
    sort_invasions();
    scenario().is_saved = 0;
}

void scenario_editor_t::price_change_get(int index, editor_price_change* price_change) {
    price_change->year = scenario().price_changes[index].year;
    price_change->resource = scenario().price_changes[index].resource;
    price_change->amount = scenario().price_changes[index].amount;
    price_change->is_rise = scenario().price_changes[index].is_rise;
}

static void sort_price_changes(void) {
    for (int i = 0; i < MAX_PRICE_CHANGES; i++) {
        if (!scenario().price_changes[i].resource)
            scenario().price_changes[i].year = 0;
    }
    for (int i = 0; i < MAX_PRICE_CHANGES; i++) {
        for (int j = MAX_PRICE_CHANGES - 1; j > 0; j--) {
            price_change_t* current = &scenario().price_changes[j];
            price_change_t* prev = &scenario().price_changes[j - 1];
            if (current->year && (!prev->year || prev->year > current->year)) {
                price_change_t tmp = *current;
                *current = *prev;
                *prev = tmp;
            }
        }
    }
}

void scenario_editor_t::price_change_delete(int index) {
    scenario().price_changes[index].year = 0;
    scenario().price_changes[index].resource = RESOURCE_NONE;
    scenario().price_changes[index].amount = 0;
    scenario().price_changes[index].is_rise = 0;
    sort_price_changes();
    scenario().is_saved = 0;
}

void scenario_editor_t::price_change_save(int index, editor_price_change* price_change) {
    scenario().price_changes[index].year = price_change->year;
    scenario().price_changes[index].resource = price_change->resource;
    scenario().price_changes[index].amount = price_change->amount;
    scenario().price_changes[index].is_rise = price_change->is_rise;
    sort_price_changes();
    scenario().is_saved = 0;
}

void scenario_editor_t::demand_change_get(int index, editor_demand_change* demand_change) {
    demand_change->year = scenario().demand_changes[index].year;
    demand_change->resource = scenario().demand_changes[index].resource;
    demand_change->route_id = scenario().demand_changes[index].route_id;
    demand_change->is_rise = scenario().demand_changes[index].is_rise;
}

static void sort_demand_changes(void) {
    for (int i = 0; i < MAX_DEMAND_CHANGES; i++) {
        if (!scenario().demand_changes[i].resource)
            scenario().demand_changes[i].year = 0;
    }
    for (int i = 0; i < MAX_DEMAND_CHANGES; i++) {
        for (int j = MAX_DEMAND_CHANGES - 1; j > 0; j--) {
            demand_change_t* current = &scenario().demand_changes[j];
            demand_change_t* prev = &scenario().demand_changes[j - 1];
            if (current->year && (!prev->year || prev->year > current->year)) {
                demand_change_t tmp = *current;
                *current = *prev;
                *prev = tmp;
            }
        }
    }
}

void scenario_editor_t::demand_change_delete(int index) {
    scenario().demand_changes[index].year = 0;
    scenario().demand_changes[index].resource = RESOURCE_NONE;
    scenario().demand_changes[index].route_id = 0;
    scenario().demand_changes[index].is_rise = 0;
    sort_demand_changes();
    scenario().is_saved = 0;
}

void scenario_editor_t::demand_change_save(int index, editor_demand_change* demand_change) {
    scenario().demand_changes[index].year = demand_change->year;
    scenario().demand_changes[index].resource = (e_resource)demand_change->resource;
    scenario().demand_changes[index].route_id = demand_change->route_id;
    scenario().demand_changes[index].is_rise = demand_change->is_rise;
    sort_demand_changes();
    scenario().is_saved = 0;
}

void scenario_editor_t::cycle_image(int forward) {
    if (forward)
        scenario().image_id++;
    else {
        scenario().image_id--;
    }
    if (scenario().image_id < 0)
        scenario().image_id = 15;

    if (scenario().image_id > 15)
        scenario().image_id = 0;

    scenario().is_saved = 0;
}

void scenario_editor_t::cycle_climate() {
    switch (scenario().climate) {
    case CLIMATE_CENTRAL:
        scenario().climate = CLIMATE_NORTHERN;
        break;
    case CLIMATE_NORTHERN:
        scenario().climate = CLIMATE_DESERT;
        break;
    case CLIMATE_DESERT:
    default:
        scenario().climate = CLIMATE_CENTRAL;
        break;
    }
    scenario().is_saved = 0;
}

void scenario_editor_t::update_subtitle(const char* new_description) {
    if (new_description && !scenario().subtitle.equal(new_description)) {
        scenario().subtitle = new_description;
        scenario().is_saved = 0;
    }
}

void scenario_editor_t::set_enemy(int enemy_id) {
    scenario().enemy_id = (e_enemy_type)enemy_id;
    scenario().is_saved = 0;
}

void scenario_editor_t::change_empire(int change) {
    scenario().empire.id += change;
    if (scenario().empire.id < 0)
        scenario().empire.id = 39;
    else if (scenario().empire.id >= 40)
        scenario().empire.id = 0;

    scenario().is_saved = 0;
}

int scenario_editor_t::is_building_allowed(int id) const {
    return scenario().allowed_buildings[id];
}

void scenario_editor_t::toggle_building_allowed(int id) {
    scenario().allowed_buildings[id] = !scenario().allowed_buildings[id];
    scenario().is_saved = 0;
}

void scenario_editor_t::set_player_rank(int rank) {
    scenario().player_rank = rank;
    scenario().is_saved = 0;
}

void scenario_editor_t::set_initial_funds(int amount) {
    scenario().finance.initial_funds = amount;
    scenario().is_saved = 0;
}

void scenario_editor_t::set_rescue_loan(int amount) {
    scenario().finance.rescue_loan = amount;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_kingdom_supplies_grain() {
    scenario().kingdom_supplies_grain = !scenario().kingdom_supplies_grain;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_flotsam() {
    scenario().env.flotsam_enabled = !scenario().env.flotsam_enabled;
    scenario().is_saved = 0;
}

int scenario_editor_t::milestone_year(int milestone_percentage) const {
    switch (milestone_percentage) {
    case 25:
        return scenario().win_criteria.milestone25_year;
    case 50:
        return scenario().win_criteria.milestone50_year;
    case 75:
        return scenario().win_criteria.milestone75_year;
    default:
        return 0;
    }
}

void scenario_editor_t::set_milestone_year(int milestone_percentage, int year) {
    switch (milestone_percentage) {
    case 25:
        scenario().win_criteria.milestone25_year = year;
        break;
    case 50:
        scenario().win_criteria.milestone50_year = year;
        break;
    case 75:
        scenario().win_criteria.milestone75_year = year;
        break;
    default:
        return;
    }
    scenario().is_saved = 0;
}

void scenario_editor_t::set_start_year(int year) {
    scenario().start_year = year;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_open_play() {
    scenario().is_open_play = !scenario().is_open_play;
    if (scenario().is_open_play)
        scenario().open_play_scenario_id = 12; // fix it to 12: first unused entry

    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_culture() {
    scenario().win_criteria.culture.enabled = !scenario().win_criteria.culture.enabled;
    scenario().is_saved = 0;
}

void scenario_editor_t::set_culture(int goal) {
    scenario().win_criteria.culture.goal = goal;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_prosperity() {
    scenario().win_criteria.prosperity.enabled = !scenario().win_criteria.prosperity.enabled;
    scenario().is_saved = 0;
}

void scenario_editor_t::set_prosperity(int goal) {
    scenario().win_criteria.prosperity.goal = goal;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_monument() {
    scenario().win_criteria.monuments.enabled = !scenario().win_criteria.monuments.enabled;
    scenario().is_saved = 0;
}

void scenario_editor_t::set_monument(int goal) {
    scenario().win_criteria.monuments.goal = goal;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_kingdom() {
    scenario().win_criteria.kingdom.enabled = !scenario().win_criteria.kingdom.enabled;
    scenario().is_saved = 0;
}

void scenario_editor_t::set_kingdom(int goal) {
    scenario().win_criteria.kingdom.goal = goal;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_population() {
    scenario().win_criteria.population.enabled = !scenario().win_criteria.population.enabled;
    scenario().is_saved = 0;
}

void scenario_editor_t::set_population(int goal) {
    scenario().win_criteria.population.goal = goal;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_time_limit() {
    scenario().win_criteria.time_limit.enabled = !scenario().win_criteria.time_limit.enabled;
    if (scenario().win_criteria.time_limit.enabled)
        scenario().win_criteria.survival_time.enabled = 0;

    scenario().is_saved = 0;
}

void scenario_editor_t::set_time_limit(int years) {
    scenario().win_criteria.time_limit.years = years;
    scenario().is_saved = 0;
}

void scenario_editor_t::toggle_survival_time() {
    scenario().win_criteria.survival_time.enabled = !scenario().win_criteria.survival_time.enabled;
    if (scenario().win_criteria.survival_time.enabled)
        scenario().win_criteria.time_limit.enabled = 0;

    scenario().is_saved = 0;
}

void scenario_editor_t::set_survival_time(int years) {
    scenario().win_criteria.survival_time.years = years;
    scenario().is_saved = 0;
}
