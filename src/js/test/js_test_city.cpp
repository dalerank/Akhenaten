#include "js/test/js_test_common.h"
#include "city/buildings.h"
#include "city/city_figures.h"
#include "city/city_houses.h"
#include "city/coverage.h"
#include "city/city_kingdome_relations.h"
#include "city/city_religion.h"
#include "city/city_finance.h"
#include "city/ratings.h"
#include "city/city_migration.h"
#include "city/city_sentiment.h"
#include "city/city_health.h"
#include "city/city_labor.h"

#include "game/sim_schedule.h"
#include "building/building_bazaar.h"
#include "building/building_fishing_wharf.h"
#include "building/building_food_mill.h"
#include "building/building_fort.h"
#include "building/building_granary.h"
#include "building/building_house.h"
#include "building/building_shipyard.h"
#include "building/building_storage_yard.h"
#include "building/building_temple_complex.h"
#include "building/monument_mastaba.h"
#include "building/monument_obelisk.h"
#include "building/monument_pyramid.h"
#include "building/monument_royal_tomb.h"
#include "city/city.h"
#include "city/city_population.h"
#include "city/city_taxes.h"
#include "city/entertainment.h"
#include "city/city_temple_complexes.h"
#include "city/city_message.h"
#include "core/random.h"
#include "core/xstring.h"
#include "das/das_missions.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "figure/figure_impl.h"
#include "figuretype/figure_bricklayer.h"
#include "figuretype/figure_carpenter.h"
#include "figuretype/figure_cartpusher.h"
#include "figuretype/figure_enemy_archer.h"
#include "figuretype/figure_enemy_elephant.h"
#include "figuretype/figure_enemy_spearman.h"
#include "figuretype/figure_enemy_transport.h"
#include "figuretype/figure_enemy_warship.h"
#include "figuretype/figure_kingdome_trader.h"
#include "figuretype/figure_trader_ship.h"
#include "figuretype/figure_transport_ship.h"
#include "figuretype/figure_war_ship.h"
#include "figuretype/figure_worker.h"
#include "scenario/mission_script.h"
#include "scenario/criteria.h"
#include "scenario/request.h"
#include "scenario/scenario.h"
#include "scenario/scenario_event_manager.h"
#include "scenario/earthquake.h"
#include "grid/grid.h"
#include "grid/image.h"
#include "grid/terrain.h"


#include <algorithm>

void __test_set_treasury(int amount) {
    city_finance().restore_treasury(amount);
}
ANK_FUNCTION_1(__test_set_treasury);

void __test_set_city_population(int amount) {
    city_population().current = amount;
}
ANK_FUNCTION_1(__test_set_city_population);

void __test_set_city_enemies(int count) {
    city_figures().enemies = (int16_t)count;
}
ANK_FUNCTION_1(__test_set_city_enemies);

int __test_request_cleared_seq() {
    return scenario_requests().last_cleared().seq;
}
ANK_FUNCTION(__test_request_cleared_seq);

int __test_request_cleared_tag_id() {
    return scenario_requests().last_cleared().tag_id;
}
ANK_FUNCTION(__test_request_cleared_tag_id);

int __test_request_cleared_resource() {
    return scenario_requests().last_cleared().resource;
}
ANK_FUNCTION(__test_request_cleared_resource);

int __test_request_cleared_fulfilled() {
    return scenario_requests().last_cleared().fulfilled;
}
ANK_FUNCTION(__test_request_cleared_fulfilled);

int __test_request_cleared_was_overdue() {
    return scenario_requests().last_cleared().was_overdue;
}
ANK_FUNCTION(__test_request_cleared_was_overdue);

static event_ph_t* __test_find_request_by_tag(int tag) {
    for (int i = 0; i < scenario().events.events_count(); ++i) {
        event_ph_t* e = scenario().events.at(i);
        if (e && e->type == EVENT_TYPE_REQUEST && e->tag_id == tag) {
            return e;
        }
    }
    return nullptr;
}

int __test_request_exists(int tag) {
    return __test_find_request_by_tag(tag) ? 1 : 0;
}
ANK_FUNCTION_1(__test_request_exists);

int __test_request_is_active(int tag) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    return (e && e->is_active) ? 1 : 0;
}
ANK_FUNCTION_1(__test_request_is_active);

int __test_request_months_left(int tag) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    return e ? (int)e->quest_months_left : -1;
}
ANK_FUNCTION_1(__test_request_months_left);

int __test_request_state(int tag) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    return e ? (int)e->event_state : -1;
}
ANK_FUNCTION_1(__test_request_state);

int __test_request_resource(int tag) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    return e ? (int)e->item.value : -1;
}
ANK_FUNCTION_1(__test_request_resource);

int __test_request_amount(int tag) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    return e ? (int)e->amount.value : -1;
}
ANK_FUNCTION_1(__test_request_amount);

int __test_request_sender_faction(int tag) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    return e ? (int)e->sender_faction : -1;
}
ANK_FUNCTION_1(__test_request_sender_faction);

// Force overdue grace with months_left months remaining (for late-fulfill tests).
void __test_request_force_overdue(int tag, int months_left) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    if (!e || !e->is_active) {
        return;
    }
    e->event_state = e_event_state_overdue;
    e->is_overdue = true;
    e->quest_months_left = (uint8_t)std::max(0, months_left);
}
ANK_FUNCTION_2(__test_request_force_overdue);

// Expire grace immediately ? refuse path on next process_active_request.
void __test_request_force_refuse_now(int tag) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    if (!e || !e->is_active) {
        return;
    }
    e->event_state = e_event_state_overdue;
    e->is_overdue = true;
    e->quest_months_left = 0;
    scenario().events.process_active_request(e->event_id);
}
ANK_FUNCTION_1(__test_request_force_refuse_now);

static void __test_request_answer(int id, int action) {
    event_ph_t* e = scenario().events.at(id);
    if (!e || e->type != EVENT_TYPE_REQUEST) {
        return;
    }
    const bool refused = action == EVENT_ACTION_REFUSED;
    const bool late = action == EVENT_ACTION_TOOLATE;
    const event_ph_date date = e->time;
    e->is_active = true;
    if (e->item.value == RESOURCE_TROOPS) {
        const game_date_t now = simtime().date();
        e->time.year = now.year;
        e->time.month = (int16_t)(now.month - e->months_initial);
        e->event_state = refused ? e_event_state_in_progress : e_event_state_troops_away;
        e->quest_months_left = late ? 255 : 0;
        city_gods().seth_protect_player_troops_months = action == EVENT_ACTION_COMPLETED;
    } else {
        e->is_overdue = refused || late;
        e->event_state = refused ? e_event_state_overdue
                         : late  ? e_event_state_dispatched_late
                                 : e_event_state_dispatched;
        e->quest_months_left = refused ? 0 : 1;
    }
    scenario().events.process_active_request(id);
    e->time = date;
}
ANK_FUNCTION_2(__test_request_answer);

static int __test_event_chain(int id, int cause) {
    const event_ph_t* linked = scenario().events.at(id);
    const event_ph_t* from = scenario().events.at(cause);
    if (!linked || !from) {
        return -1;
    }
    scenario().events.chain(*linked, *from, EVENT_ACTION_COMPLETED);
    return scenario().events.events_count() - 1;
}
ANK_FUNCTION_2(__test_event_chain);

static int __test_event_date(int id) {
    const event_ph_t* e = scenario().events.at(id);
    return e ? e->time.year * 12 + e->time.month : -1;
}
ANK_FUNCTION_1(__test_event_date);

// Tag-targeted fulfill (visible-index dispatch is ambiguous when a mission has many requests):
// the dispatched goods arrive at once.
void __test_request_force_fulfill(int tag, int as_late) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    if (!e || !e->is_active) {
        return;
    }
    e->is_overdue = as_late != 0;
    e->event_state = as_late ? e_event_state_dispatched_late : e_event_state_dispatched;
    e->quest_months_left = 1;
    scenario().events.process_active_request(e->event_id);
}
ANK_FUNCTION_2(__test_request_force_fulfill);

// Advisor-style dispatch (RESOURCE_TROOPS + defeat ? distant battle; B8).
void __test_request_dispatch_by_tag(int tag) {
    event_ph_t* e = __test_find_request_by_tag(tag);
    if (!e || !e->is_active) {
        return;
    }
    scenario_requests().dispatch_event(e->event_id);
}
ANK_FUNCTION_1(__test_request_dispatch_by_tag);

int __test_last_message_eventmsg_phrase_id() {
    const int n = message_manager().count();
    if (n <= 0) {
        return -1;
    }
    return message_manager().get(n - 1).eventmsg_phrase_id;
}
ANK_FUNCTION(__test_last_message_eventmsg_phrase_id);

static void __test_sentiment_set(int value) {
    city_sentiment().value = value;
}
ANK_FUNCTION_1(__test_sentiment_set);

static int __test_sentiment_religion_contribution() {
    return city_sentiment().calc_contribution_religion_coverage();
}
ANK_FUNCTION(__test_sentiment_religion_contribution);

static int __test_migration_update_status() {
    city_migration().update_status();
    return city_migration().percentage;
}
ANK_FUNCTION(__test_migration_update_status);

static int __test_migration_percentage_by_unemployment() {
    return city_migration().percentage_by_unemployments;
}
ANK_FUNCTION(__test_migration_percentage_by_unemployment);

static int __test_migration_send_emigrants(int num_people) {
    return city_migration().send_emigrants(num_people);
}
ANK_FUNCTION_1(__test_migration_send_emigrants);

static int __test_kingdom_rating() {
    return city_kingdome().rating;
}
ANK_FUNCTION(__test_kingdom_rating);

static void __test_kingdom_set_rating(int value) {
    city_kingdome().rating = (uint8_t)std::clamp(value, 0, 100);
}
ANK_FUNCTION_1(__test_kingdom_set_rating);

// Draws one crt rand() and returns the low 31 bits of the new state: output bits 16..30, peek gives bits 0..15.
// Bit 31 never reaches a later output, so JS can predict every following roll from this.
static int __test_crt_sync_state31() {
    const int high = anti_scum_random_15bit();
    const int low = anti_scum_random_15bit(false);
    return (high << 16) | low;
}
ANK_FUNCTION(__test_crt_sync_state31);

static void __test_crt_srand(int seed) {
    anti_scum_srand((uint32_t)seed);
}
ANK_FUNCTION_1(__test_crt_srand);

static int __test_ra_harsh_trade_months() {
    return city_gods().ra_harshly_reduced_trading_months_left;
}
ANK_FUNCTION(__test_ra_harsh_trade_months);

static int __test_ra_no_traders_months() {
    return city_gods().ra_no_traders_months_left;
}
ANK_FUNCTION(__test_ra_no_traders_months);

static void __test_ra_clear_curse_months() {
    city_gods().ra_harshly_reduced_trading_months_left = 0;
    city_gods().ra_no_traders_months_left = 0;
}
ANK_FUNCTION(__test_ra_clear_curse_months);

static void __test_house_calculate_culture_aggregates() {
    city_houses().calculate_culture_aggregates();
}
ANK_FUNCTION(__test_house_calculate_culture_aggregates);

static void __test_update_religion_supply_houses() {
    city_building_stats().update_religion_supply_houses();
}
ANK_FUNCTION(__test_update_religion_supply_houses);

static void __test_health_update_coverage() {
    city_health().update_coverage();
}
ANK_FUNCTION(__test_health_update_coverage);

static void __test_government_distribute_treasury() {
    city_finance().distribute_treasury();
}
ANK_FUNCTION(__test_government_distribute_treasury);

static int __test_city_has_palace() {
    return city_building_stats().has_palace() ? 1 : 0;
}
ANK_FUNCTION(__test_city_has_palace);

static void __test_set_god_status(e_god god, int status) {
    if (god < 0 || god >= MAX_GODS) {
        return;
    }
    city_gods().set_god_known((e_god)god, (e_god_status)status);
}
ANK_FUNCTION_2(__test_set_god_status);

static int __test_god_blessing_done(e_god god) {
    if (god < 0 || god >= MAX_GODS) {
        return -1;
    }
    return city_gods().gods[god].blessing_done ? 1 : 0;
}
ANK_FUNCTION_1(__test_god_blessing_done);

static void __test_set_god_blessing_done(e_god god, bool done) {
    if (god < 0 || god >= MAX_GODS) {
        return;
    }
    city_gods().gods[god].blessing_done = done;
}
ANK_FUNCTION_2(__test_set_god_blessing_done);

static int __test_building_fire_risk_increase(int bid, int model_fire) {
    building* b = building_get(bid);
    return (b && b->is_valid()) ? b->dcast()->get_fire_risk(model_fire) : -1;
}
ANK_FUNCTION_2(__test_building_fire_risk_increase);

static int __test_god_coverage_total(e_god god) {
    if (god < 0 || god >= MAX_GODS) {
        return -1;
    }
    city_building_stats().update_counters();
    const auto& p = city_gods().gods[god].static_params();
    return city_gods().god_coverage_total((e_god)god, p.shrine_type, p.temple_type, p.complex_type);
}
ANK_FUNCTION_1(__test_god_coverage_total);

static void __test_scenario_var_set_string(pcstr name, pcstr value) {
    scenario().vars.set_string(name, value);
}
ANK_FUNCTION_2(__test_scenario_var_set_string);

static void __test_city_update_month() {
    g_simulation.schedule.run(SIM_PHASE_MONTH_CITY, simtime().tick);
}
ANK_FUNCTION(__test_city_update_month);

static void __test_mission_advance_month(int years_since_start, int month) {
    das_missions().game_event("event_advance_month", {{"years_since_start", years_since_start}, {"month", month}});
}
ANK_FUNCTION_2(__test_mission_advance_month);

static int __test_mission_events_due(int id, int years_since_start, int month) {
    const auto& calendar = das_missions().script(id)->timeline.calendar;
    return (int)std::count_if(calendar.begin(), calendar.end(),
      [&](const mission_event_t& row) { return row.is_due(years_since_start, month); });
}
ANK_FUNCTION_3(__test_mission_events_due);

static void __test_mission_request_cleared(int tag, int fulfilled, int was_overdue) {
    das_missions().game_event("event_request_cleared",
      {{"tag_id", tag}, {"fulfilled", fulfilled}, {"was_overdue", was_overdue}, {"defeated", 0}});
}
ANK_FUNCTION_3(__test_mission_request_cleared);

static int __test_event_id_by_tag(int tag) {
    for (int i = 0; i < scenario().events.events_count(); i++) {
        if (scenario().events.at(i)->tag_id == tag) {
            return i;
        }
    }
    return -1;
}
ANK_FUNCTION_1(__test_event_id_by_tag);

static int __test_event_sweep_countdown(int event_id) {
    const event_ph_t* e = scenario().events.at(event_id);
    return e ? e->data.sweep.countdown : -1;
}
ANK_FUNCTION_1(__test_event_sweep_countdown);

static void __test_scenario_events_tick(int n) {
    for (int i = 0; i < n; i++) {
        scenario().events.update_tick();
    }
}
ANK_FUNCTION_1(__test_scenario_events_tick);

static int __test_blood_river_sweep_active() {
    return scenario().events.blood_river_sweep_active() ? 1 : 0;
}
ANK_FUNCTION(__test_blood_river_sweep_active);

static building_house* test_house(int bid) {
    building* b = building_get(bid);
    return (b && b->is_valid()) ? b->dcast_house() : nullptr;
}

static int __test_house_water_supply(int bid) {
    building_house* h = test_house(bid);
    return h ? h->runtime_data().water_supply : -1;
}
ANK_FUNCTION_1(__test_house_water_supply);

static void __test_house_set_water_supply(int bid, int v) {
    if (building_house* h = test_house(bid)) {
        h->runtime_data().water_supply = (uint8_t)v;
    }
}
ANK_FUNCTION_2(__test_house_set_water_supply);

static int __test_house_happiness(int bid) {
    building_house* h = test_house(bid);
    return h ? h->runtime_data().house_happiness : -1;
}
ANK_FUNCTION_1(__test_house_happiness);

static void __test_house_set_happiness(int bid, int v) {
    if (building_house* h = test_house(bid)) {
        h->runtime_data().house_happiness = (uint8_t)v;
    }
}
ANK_FUNCTION_2(__test_house_set_happiness);

static void __test_set_earthquake_point(int x, int y) {
    scenario().earthquake_point = (x < 0 || y < 0) ? tile2i::invalid : tile2i(x, y);
}
ANK_FUNCTION_2(__test_set_earthquake_point);

static void __test_earthquake_tick(int n) {
    for (int i = 0; i < n; i++) {
        scenario_earthquake_process();
    }
}
ANK_FUNCTION_1(__test_earthquake_tick);

static int __test_event_state(int event_id) {
    const event_ph_t* e = scenario().events.at(event_id);
    return e ? (int)e->event_state : -1;
}
ANK_FUNCTION_1(__test_event_state);

// Front i of an earthquake event as x * 1000 + y.
static int __test_earthquake_front(int event_id, int i) {
    const event_ph_t* e = scenario().events.at(event_id);
    if (!e || i < 0 || i > 3) {
        return -1;
    }
    return e->data.earthquake.locations[2 * i] * 1000 + e->data.earthquake.locations[2 * i + 1];
}
ANK_FUNCTION_2(__test_earthquake_front);

static int __test_earthquake_duration(int event_id) {
    const event_ph_t* e = scenario().events.at(event_id);
    return e ? e->data.earthquake.duration : -1;
}
ANK_FUNCTION_1(__test_earthquake_duration);

static int __test_earthquake_tile_free(int x, int y) {
    return map_terrain_is(MAP_OFFSET(x, y), TERRAIN_ELEVATION | TERRAIN_ROCK | TERRAIN_WATER) ? 0 : 1;
}
ANK_FUNCTION_2(__test_earthquake_tile_free);

// Makes a tile meadow with a stale image id, to see whether a refresh redraws it.
static void __test_map_set_meadow(int x, int y, int image_id) {
    map_terrain_add(MAP_OFFSET(x, y), TERRAIN_MEADOW);
    map_image_set(MAP_OFFSET(x, y), image_id);
}
ANK_FUNCTION_3(__test_map_set_meadow);

static int __test_map_image(int x, int y) {
    return map_image_at(MAP_OFFSET(x, y));
}
ANK_FUNCTION_2(__test_map_image);

static int __test_gift_reply(int event_id, int button) {
    return scenario().events.gift_reply(event_id, (e_gift_button)button) ? 1 : 0;
}
ANK_FUNCTION_2(__test_gift_reply);

static int __test_treasury() {
    return city_finance().treasury();
}
ANK_FUNCTION(__test_treasury);

static void __test_simtime_set_month(int month) {
    simtime().month = std::clamp(month, 0, 11);
}
ANK_FUNCTION_1(__test_simtime_set_month);

static void __test_city_ratings_update(int is_yearly_update) {
    city_ratings().update(is_yearly_update != 0);
}
ANK_FUNCTION_1(__test_city_ratings_update);

static void __test_city_update_prosperity() {
    city_ratings().update_prosperity_rating();
}
ANK_FUNCTION(__test_city_update_prosperity);

static void __test_city_update_culture() {
    city_ratings().update_culture_rating();
}
ANK_FUNCTION(__test_city_update_culture);

static void __test_coverage_set(pcstr field, int value) {
    auto& c = city_coverage();
    const xstring name(field);
    if (name == "booth")
        c.booth = value;
    else if (name == "bandstand")
        c.bandstand = value;
    else if (name == "pavilion")
        c.pavilion = value;
    else if (name == "senet_house")
        c.senet_house = value;
    else if (name == "zoo")
        c.zoo = value;
    else if (name == "school")
        c.school = value;
    else if (name == "library")
        c.library = value;
    else if (name == "religion")
        city_gods().coverage_common = (uint8_t)value;
    else if (name == "dentist")
        c.dentist = (uint8_t)value;
    else if (name == "physician")
        c.physician = (uint8_t)value;
    else if (name == "mortuary")
        c.mortuary = (uint8_t)value;
    else
        logs::error("[test] __test_coverage_set: unknown field %s", field);
}
ANK_FUNCTION_2(__test_coverage_set);

static int __test_house_tax_units(int bid) {
    auto* house = building_get(bid)->dcast_house();
    return house ? city_taxes().house_monthly_tax_units(house) : -1;
}
ANK_FUNCTION_1(__test_house_tax_units);

// The house model of the current difficulty.
static int __test_house_model_value(int bid, pcstr field) {
    auto* house = building_get(bid)->dcast_house();
    if (!house) {
        return -1;
    }
    const xstring name(field);
    if (name == "prosperity")
        return house->model().prosperity;
    if (name == "tax_multiplier")
        return house->model().tax_multiplier;
    logs::error("[test] __test_house_model_value: unknown field %s", field);
    return -1;
}
ANK_FUNCTION_2(__test_house_model_value);

// Sets a per-difficulty scenario meta table to five copies of value; a negative value clears it.
static void __test_scenario_meta_tax(pcstr field, int value) {
    const xstring name(field);
    int_dcy* table = nullptr;
    if (name == "tax_percentage")
        table = &scenario().meta.tax_percentage;
    else if (name == "house_tax_multipliers")
        table = &scenario().meta.house_tax_multipliers;
    if (!table) {
        logs::error("[test] __test_scenario_meta_tax: unknown field %s", field);
        return;
    }
    table->value.clear();
    for (int i = 0; value >= 0 && i < 5; ++i) {
        table->value.push_back(value);
    }
}
ANK_FUNCTION_2(__test_scenario_meta_tax);

static void __test_ratings_set(int culture, int prosperity, int prosperity_max) {
    city_ratings().culture = culture;
    city_ratings().prosperity = prosperity;
    city_ratings().prosperity_max = prosperity_max;
}
ANK_FUNCTION_3(__test_ratings_set);

// Last year's finance and the other inputs the OG prosperity change reads.
static void __test_finance_last_year_set(pcstr field, int value) {
    auto& f = city_finance();
    const xstring name(field);
    if (name == "taxes")
        f.last_year.income.taxes = value;
    else if (name == "exports")
        f.last_year.income.exports = value;
    else if (name == "donated")
        f.last_year.income.donated = value;
    else if (name == "gold_delivered")
        f.last_year.income.gold_delivered = value;
    else if (name == "imports")
        f.last_year.expenses.imports = value;
    else if (name == "wages")
        f.last_year.expenses.wages = value;
    else if (name == "construction")
        f.last_year.expenses.construction = value;
    else if (name == "construction_this_year")
        f.this_year.expenses.construction = value;
    else if (name == "interest")
        f.last_year.expenses.interest = value;
    else if (name == "salary")
        f.last_year.expenses.salary = value;
    else if (name == "income_total")
        f.last_year.income.total = value;
    else if (name == "expenses_total")
        f.last_year.expenses.total = value;
    else if (name == "wage_rate_paid_last_year")
        f.wage_rate_paid_last_year = value;
    else if (name == "wages_kingdome")
        f.wages_kingdome = (int8_t)value;
    else if (name == "tribute_not_paid_last_year")
        f.tribute_not_paid_last_year = !!value;
    else if (name == "tribute_not_paid_total_years")
        f.tribute_not_paid_total_years = (uint8_t)value;
    else if (name == "workers_needed")
        city_labor().workers_needed = value;
    else if (name == "unemployment_percentage")
        city_labor().unemployment_percentage = (int8_t)value;
    else if (name == "senet_house_plays")
        city_entertainment().senet_house_plays = value;
    else
        logs::error("[test] __test_finance_last_year_set: unknown field %s", field);
}
ANK_FUNCTION_2(__test_finance_last_year_set);

void __test_scenario_init_max_year() {
    scenario_criteria().init_max_year();
}
ANK_FUNCTION(__test_scenario_init_max_year);

static pcstr __test_sim_schedule() {
    static std::string out;
    out.clear();
    for (const sim_step& step : g_simulation.schedule.steps()) {
        out += sim_schedule_t::phase_name(step.phase).c_str();
        out += ":";
        out += sim_schedule_t::step_name(step.id).c_str();
        if (step.slot >= 0) {
            out += "@" + std::to_string(step.slot);
        }
        out += ";";
    }
    return out.c_str();
}
ANK_FUNCTION(__test_sim_schedule);

void __test_city_population_set_at_age(int index, int value) {
    if (index < 0 || index >= 100) {
        return;
    }
    city_population().at_age[index] = (uint16_t)std::clamp(value, 0, 65535);
}
ANK_FUNCTION_2(__test_city_population_set_at_age)
