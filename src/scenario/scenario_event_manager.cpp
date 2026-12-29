#include "scenario_event_manager.h"
#include "city/city_houses.h"
#include "city/city_kingdome_relations.h"
#include "city/city_health.h"
#include "core/app_module.h"
#include "game/sim_schedule.h"
#include "core/xvalue.h"

#include "building/building.h"
#include "building/building_house.h"
#include "building/building_granary.h"
#include "building/building_storage_yard.h"
#include "building/building_type.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_floods.h"
#include "city/city_message.h"
#include "city/city_population.h"
#include "city/city_trade.h"
#include "core/string.h"
#include "core/log.h"
#include "core/variant.h"
#include "das/das_vm.h"
#include "event_phrases.h"
#include "event_reasons.h"
#include "io/gamefiles/lang.h"
#include "empire/empire.h"
#include "empire/empire_city.h"
#include "empire/trade_prices.h"
#include "empire/trade_route.h"
#include "io/io.h"
#include "core/random.h"
#include "game/mission.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "game/game_events.h"
#include "request.h"
#include "scenario/editor.h"
#include "js/js_register.h"
#include "city/city.h"
#include "city/city_figures.h"
#include "city/city_resource.h"
#include "core/console_command.h"
#include "scenario/distant_battle.h"
#include "scenario/mission_script.h"
#include "scenario/scenario.h"
#include "scenario/scenario_invasion.h"
#include "game/localization.h"
#include "figure/enemy_army.h"
#include "figure/formation.h"
#include "figuretype/figure_enemy_transport.h"
#include "grid/figure.h"
#include "grid/terrain.h"
#include "game/game_config.h"
#include "core/svector.h"

#include <algorithm>
#include <array>
#include <climits>
#include <cmath>
#include <cstdlib>
#include <vector>

static bool is_favour_trigger(e_event_trigger_type t) {
    return t == EVENT_TRIGGER_BY_FAVOUR || t == EVENT_TRIGGER_BY_FAVOUR_IN_USE;
}

const e_event_type_tokens_t ANK_CONFIG_ENUM(e_event_type_tokens);
const e_event_state_tokens_t e_event_state_tokens;
const e_event_trigger_type_tokens_t ANK_CONFIG_ENUM(e_event_trigger_type_tokens);
const e_event_attack_tokens_t ANK_CONFIG_ENUM(e_event_attack_tokens);
const e_event_invader_tokens_t ANK_CONFIG_ENUM(e_event_invader_tokens);
const e_event_subtype_tokens_t ANK_CONFIG_ENUM(e_event_subtype_tokens);

// Alias names that share numeric ids with the token_holder primaries (first name at
// each value). js_register_token allows multiple globals → same int.
void register_event_subtype_aliases(config::type_enum);
namespace config {
int ANK_CONFIG_PULL_VAR_NAME(register_event_subtype_aliases) = 1;
}
static config::EnumIterator ANK_CONFIG_CC1(config_handler, __LINE__)(register_event_subtype_aliases);
void register_event_subtype_aliases(config::type_enum e) {
    auto js_register_token = e.sink ? e.sink : &::js_register_token;
    js_register_token(EVENT_SUBTYPE_CITY_FELL_TO_ENEMY, "EVENT_SUBTYPE_CITY_FELL_TO_ENEMY");
    js_register_token(EVENT_SUBTYPE_GENERIC_REQUEST, "EVENT_SUBTYPE_GENERIC_REQUEST");
    js_register_token(EVENT_SUBTYPE_FOREIGN_CITY_CONQUERED, "EVENT_SUBTYPE_FOREIGN_CITY_CONQUERED");
    js_register_token(EVENT_SUBTYPE_CITY_ASKS_FOR_TROOPS, "EVENT_SUBTYPE_CITY_ASKS_FOR_TROOPS");
    js_register_token(EVENT_SUBTYPE_DISTANT_BATTLE, "EVENT_SUBTYPE_DISTANT_BATTLE");
    js_register_token(EVENT_SUBTYPE_NEW_TRADE_ROUTE, "EVENT_SUBTYPE_NEW_TRADE_ROUTE");
    js_register_token(EVENT_SUBTYPE_REQ_FOR_FESTIVAL, "EVENT_SUBTYPE_REQ_FOR_FESTIVAL");
    js_register_token(EVENT_SUBTYPE_LOST_TRADE_ROUTE, "EVENT_SUBTYPE_LOST_TRADE_ROUTE");
    js_register_token(EVENT_SUBTYPE_CONSTRUCTION_PROJECT, "EVENT_SUBTYPE_CONSTRUCTION_PROJECT");
}

struct invader_phrases_t {
    e_phrase_message title;
    std::array<e_phrase_message, 5> warnings;
    e_phrase_message city_attacked;
    e_phrase_message no_reason;
    e_phrase_message low_kingdom;
    int disembarked = -1; // OG scenario_invasion_landing_message; -1: no message
};
ANK_CONFIG_STRUCT(invader_phrases_t, title, warnings, city_attacked, no_reason, low_kingdom, disembarked)

struct invader_properties_t {
    invader_phrases_t phrases;
};
ANK_CONFIG_STRUCT(invader_properties_t, phrases)

invader_properties_t DAS_CONFIG_TABLE(invader_enemy);
invader_properties_t DAS_CONFIG_TABLE(invader_egypt);
invader_properties_t DAS_CONFIG_TABLE(invader_pharaoh);
invader_properties_t DAS_CONFIG_TABLE(invader_bedouins);

static const invader_phrases_t& invader_phrases(int invader) {
    static const std::array<const invader_properties_t*, EVENT_INVADER_MAX - EVENT_INVADER_ENEMY> invaders
      = {&invader_enemy, &invader_egypt, &invader_pharaoh, &invader_bedouins};
    if (invader < EVENT_INVADER_ENEMY || invader >= EVENT_INVADER_MAX) {
        invader = EVENT_INVADER_ENEMY;
    }
    return invaders[invader - EVENT_INVADER_ENEMY]->phrases;
}

events_data_t& event_manager_t::scenario_events_data() {
    return xvalue<events_data_t>::ref();
}

declare_console_command_p(run_scenario_event) {
    int tag_id = args.next_int(0);

    if (!tag_id) {
        return;
    }

    event_ph_t* it = event_manager_t::find_event_by_tag(tag_id);
    if (!it) {
        return;
    }

    auto date = simtime().date();
    it->event_trigger_type = EVENT_TRIGGER_ONCE;
    it->time.year = date.year;
    it->time.month = date.month;
    scenario().events.process_events();
}

uint16_t event_ph_t::first_reason() const {
    // Empty slot = 0xffff. Must compare as uint16_t: `p != -1` after int promotion
    // never filters 0xffff (65535 != -1).
    auto it = std::find_if(reasons.begin(), reasons.end(), [](uint16_t p) { return p != 0xffff; });
    return it != reasons.end() ? *it : 0xffff;
}

void event_ph_t::set_param(pcstr name, int param) {
    bstring32 pname(name);
    if (pname == "months_initial") { months_initial = param; return; }
    if (pname == "amount") { amount.value = param; return; }
    if (pname == "subtype") { subtype = (int8_t)param; return; }
    if (pname == "year") { time.year = (int16_t)param; return; }
    if (pname == "month") { time.month = (int16_t)param; return; }
    if (pname == "delay" && type == EVENT_TYPE_EARTHQUAKE) {
        data.earthquake.delay = (int16_t)param;
        return;
    }
}

void event_ph_t::remember_cause(const event_ph_t& cause) {
    parent_item = (int8_t)cause.item.value;
    parent_amount = cause.amount.value;
    parent_city = (uint8_t)(event_manager_t::event_city(cause) + 1);
}

// OG scenario value: a fixed value, or with min/max a new roll for each chained copy (randomize_event_fields).
void event_ph_value::archive_load(archive arch) {
    f_min = (int16_t)arch.r_int("min", -1);
    f_max = (int16_t)arch.r_int("max", -1);
    f_fixed = (f_min >= 0 && f_max >= 0) ? -1 : value;
}

void event_ph_t::archive_load(archive arch) {
    // Optional alias: resource: RESOURCE_* overlays item.value (requests/gifts/prices).
    const e_resource resource = arch.r_type<e_resource>("resource");
    if (resource != RESOURCE_NONE) {
        item.value = resource;
    }
    time.year_min = time.year;
    time.year_max = time.year;
    if (type == EVENT_TYPE_EARTHQUAKE) {
        data.earthquake.delay = (int16_t)arch.r_int("delay", 0);
    }
    if (type == EVENT_TYPE_INVASION) {
        phrase_var = (int8_t)arch.r_int("warships", 0);
    }
}

void event_manager_t::load_mission_metadata(const mission_id_t& missionid) {
    auto& sc_events = scenario_events_data();

    // Events come only from the mission script; whatever the map/pak loaded is dropped.
    sc_events.event_list.clear();
    const mission_script_t::ptr script = mission_script_t::find(missionid);
    if (!script || !script->enable_scenario_events) {
        sc_events.event_list.push_back({}); // empty header for old-engine compatibility
        return;
    }

    sc_events.event_list = script->events;
    for (int i = 0; i < (int)sc_events.event_list.size(); ++i) {
        event_ph_t& event = sc_events.event_list[i];
        event.event_id = i;
        event.parent_id = -1;
        if (event.event_trigger_type == EVENT_TRIGGER_ONCE || event.event_trigger_type == EVENT_TRIGGER_RECURRING) {
            update_randomized_values(event);
            event.time.year = event.time.roll_year();
        }
    }

    // first element should contain number of all elements
    if (!sc_events.event_list.empty()) {
        sc_events.event_list.front().num_total_header = sc_events.event_list.size();
    }
}

void event_manager_t::load_custom_map_events(const mission_id_t& missionid) {
    const mission_script_t::ptr script = mission_script_t::find(missionid);
    if (script && script->enable_scenario_events) {
        load_mission_metadata(missionid);
    }
}

bool event_manager_t::is_disposable(const event_ph_t& e) const {
    if (e.is_active) {
        return false;
    }
    switch (e.type) {
    case EVENT_TYPE_NONE:
    case EVENT_TYPE_EARTHQUAKE:
    case EVENT_TYPE_DISTANT_BATTLE:
    case EVENT_TYPE_DISTANT_BATTLE_WON:
        return false;
    case EVENT_TYPE_INVASION:
        return scenario().meta.runs_invasions;
    case EVENT_TYPE_REQUEST:
        return e.item.value != RESOURCE_TROOPS || e.event_state == e_event_state_received
               || e.event_state == e_event_state_failed;
    case EVENT_TYPE_BLOOD_RIVER:
        return e.data.sweep.countdown <= 0;
    default:
        return true;
    }
}

bool event_manager_t::is_finished(const event_ph_t& e) const {
    return e.event_trigger_type == EVENT_TRIGGER_ALREADY_FIRED && is_disposable(e);
}

bool event_manager_t::is_repeated_template(const event_ph_t& e) const {
    if (e.event_trigger_type != EVENT_TRIGGER_ONLY_VIA_EVENT) {
        return false;
    }
    const auto& list = scenario_events_data().event_list;
    return std::any_of(list.begin(), list.begin() + e.event_id, [&e](const event_ph_t& first) {
        return first.tag_id == e.tag_id && first.event_trigger_type == EVENT_TRIGGER_ONLY_VIA_EVENT;
    });
}

bool event_manager_t::is_referenced(const event_ph_t& e) const {
    const auto& list = scenario_events_data().event_list;
    return std::any_of(list.begin(), list.end(), [this, id = e.event_id](const event_ph_t& other) {
        return other.event_id != id
               && ((other.parent_id == id && !is_finished(other)) || other.on_completed_action == id
                   || other.on_refusal_action == id || other.on_too_late_action == id || other.on_defeat_action == id);
    });
}

int event_manager_t::oldest_spent_event(int keep_id) const {
    const auto& list = scenario_events_data().event_list;
    int oldest = -1;
    for (int id = 1; id < (int)list.size(); id++) {
        const event_ph_t& e = list[id];
        if (id == keep_id || (oldest >= 0 && !(e.date() < list[oldest].date()))) {
            continue;
        }
        if ((is_finished(e) || is_repeated_template(e)) && !is_referenced(e)) {
            oldest = id;
        }
    }
    return oldest;
}

void event_manager_t::release_event(int id) {
    auto& list = scenario_events_data().event_list;
    const event_ph_t spent = list[id];
    message_manager().withdraw_gift(id);
    list[id] = event_ph_t{};
    list[id].event_id = (int16_t)id;
    for (int outcome_id :
      {spent.on_completed_action, spent.on_refusal_action, spent.on_too_late_action, spent.on_defeat_action}) {
        event_ph_t* outcome = at(outcome_id);
        if (outcome && outcome->event_trigger_type == EVENT_TRIGGER_ONLY_VIA_EVENT && outcome->date() == spent.date()
            && is_disposable(*outcome) && !is_referenced(*outcome)) {
            outcome->event_trigger_type = EVENT_TRIGGER_ALREADY_FIRED;
        }
    }
}

event_ph_t* event_manager_t::add_event(int keep_id) {
    auto& list = scenario_events_data().event_list;
    int id = (int)list.size();
    if (list.full()) {
        id = oldest_spent_event(keep_id);
        if (id < 0) {
            logs::error("scenario events: all %d are in use, the new one is dropped", MAX_EVENTS);
            return nullptr;
        }
        release_event(id);
    } else {
        list.push_back({});
    }
    event_ph_t& event = list[id];
    event = event_ph_t{};
    event.event_id = (int16_t)id;
    list.front().num_total_header = (int16_t)list.size();
    return &event;
}

event_ph_t* event_manager_t::create_good_request(int tag, e_resource r, int amount, int months_initial, int8_t subtype,
  e_event_trigger_type trigger, int8_t city_id) {
    event_ph_t* added = add_event();
    if (!added) {
        return nullptr;
    }
    event_ph_t& request = *added;
    request.type = EVENT_TYPE_REQUEST;
    request.time.year = simtime().years_since_start();
    request.time.month = simtime().month;
    request.item = {(int16_t)r, (int16_t)r, -1, -1};
    request.sender_faction = 1;
    request.amount = {(int16_t)amount, (int16_t)amount, -1, -1};
    request.subtype = subtype;
    request.event_trigger_type = trigger;
    request.tag_id = tag;
    request.city_id = city_id;
    request.location_fields = { -1, -1, -1, -1 };
    request.months_initial = months_initial;
    request.on_completed_action = -1;
    request.on_refusal_action = -1;
    request.on_too_late_action = -1;
    request.on_defeat_action = -1;
    return added;
}

void event_manager_t::create_pharaoh_gift(int tag, e_resource r, int amount) {
    event_ph_t* added = add_event();
    if (!added) {
        return;
    }
    event_ph_t& event = *added;
    event.type = EVENT_TYPE_GIFT_FROM_PHARAOH;
    event.time.year = simtime().years_since_start();
    event.time.month = simtime().month;
    event.item.value = r;
    event.sender_faction = 1;
    event.amount.value = amount;
    event.tag_id = tag;
    event.location_fields = {-1, -1, -1, -1};
    event.parent_id = -1;
    event.on_completed_action = -1;
    event.on_refusal_action = -1;
    event.on_too_late_action = -1;
    event.on_defeat_action = -1;
    event.reasons = {0xffff, 0xffff, 0xffff, 0xffff};
}

void event_manager_t::create_foreign_army_attack_warning(int tag, int8_t sender_faction, int months_initial,
                                                         int invader) {
    event_ph_t* added = add_event();
    if (!added) {
        return;
    }
    event_ph_t& event = *added;
    event.type = EVENT_TYPE_FOREIGN_ARMY_ATTACK_WARNING;
    event.time.year = simtime().years_since_start();
    event.time.month = simtime().month;
    event.tag_id = tag;
    event.location_fields = { -1, -1, -1, -1 };
    event.sender_faction = sender_faction;
    event.months_initial = (uint8_t)(months_initial > 0 ? months_initial : 0);
    event.quest_months_left = event.months_initial;
    event.item.value = invader;
    event.event_state = e_event_state_initial;
}

void event_manager_t::create_distant_battle(int tag, pcstr city, vec2i pos) {
    event_ph_t* added = add_event();
    if (!added) {
        return;
    }
    event_ph_t& event = *added;
    event.type = EVENT_TYPE_DISTANT_BATTLE;
    event.time.year = simtime().years_since_start();
    event.time.month = simtime().month;
    event.tag_id = tag;
    const auto city_ptr = empire().city(city);
    event.city_id = city_ptr ? city_ptr->name_id : 0;
    event.location_fields = { -1, -1, -1, -1 };
    // event.sender_faction = sender_faction;
    event.event_state = e_event_state_initial;
}

void event_manager_t::win_distant_battle(int tag, pcstr city, vec2i pos) {
    event_ph_t* added = add_event();
    if (!added) {
        return;
    }
    event_ph_t& event = *added;
    event.type = EVENT_TYPE_DISTANT_BATTLE_WON;
    event.time.year = simtime().years_since_start();
    event.time.month = simtime().month;
    event.tag_id = tag;
    const auto city_ptr = empire().city(city);
    event.city_id = city_ptr ? city_ptr->name_id : 0;
    event.location_fields = { -1, -1, -1, -1 };
    // event.sender_faction = sender_faction;
    event.event_state = e_event_state_initial;
}

event_ph_t* event_manager_t::create_chain_event(int tag, e_event_type type, int amount, e_resource resource,
  int8_t subtype, int8_t city_id, e_event_trigger_type trigger) {
    event_ph_t* added = add_event();
    if (!added) {
        return nullptr;
    }
    event_ph_t& event = *added;
    event.type = type;
    event.amount.value = amount;
    event.amount.f_fixed = (int16_t)amount;
    event.amount.f_max = -1; // keep fixed through update_randomized_values on clone
    event.item.value = resource;
    event.item.f_fixed = (int16_t)resource;
    event.item.f_max = -1;
    event.subtype = subtype;
    event.city_id = city_id;
    event.tag_id = tag;
    event.time.year = simtime().years_since_start();
    event.time.month = simtime().month;
    event.event_trigger_type = trigger;
    event.location_fields = { -1, -1, -1, -1 };
    event.on_completed_action = -1;
    event.on_refusal_action = -1;
    event.on_too_late_action = -1;
    event.on_defeat_action = -1;
    event.reasons = {0xffff, 0xffff, 0xffff, 0xffff};
    return added;
}

int event_manager_t::create_invasion(const invasion_event_desc &desc) {
    event_ph_t* added = add_event();
    if (!added) {
        return -1;
    }
    event_ph_t& event = *added;
    event.type = EVENT_TYPE_INVASION;
    event.tag_id = desc.tag;
    event.event_trigger_type = desc.trigger;
    event.time = {(int16_t)desc.year, (int16_t)desc.month, (int16_t)desc.year, (int16_t)desc.year};
    event.item = {(int16_t)desc.invader, (int16_t)desc.invader, -1, -1};
    event.amount = {(int16_t)desc.amount, (int16_t)desc.amount, -1, -1};
    event.months_initial = desc.months_initial;
    event.location_fields = {(int16_t)desc.route, (int16_t)desc.route, -1, -1};
    event.route_fields = {(int16_t)desc.empire_route, (int16_t)desc.empire_route, -1, -1};
    event.invasion_attack_target = desc.attack_target;
    event.parent_id = -1;
    event.on_completed_action = -1;
    event.on_refusal_action = -1;
    event.on_too_late_action = -1;
    event.on_defeat_action = -1;
    event.reasons = {0xffff, 0xffff, 0xffff, 0xffff};
    return event.event_id;
}

event_ph_t* event_manager_t::find_event_by_tag(int tag) {
    auto it = std::find_if(scenario_events_data().event_list.begin(), scenario_events_data().event_list.end(),
      [tag](auto& p) { return p.tag_id == tag; });
    return (it == scenario_events_data().event_list.end()) ? nullptr : &*it;
}

event_ph_t* event_manager_t::find_outcome_by_tag(int tag) {
    auto& list = scenario_events_data().event_list;
    auto it = std::find_if(list.begin(), list.end(),
      [tag](const event_ph_t& e) { return e.tag_id == tag && e.event_trigger_type == EVENT_TRIGGER_ONLY_VIA_EVENT; });
    return it == list.end() ? find_event_by_tag(tag) : &*it;
}

void event_manager_t::set_request_completed_action(int master_tag, int slave_tag) {
    event_ph_t *master = find_event_by_tag(master_tag);
    event_ph_t* slave = find_outcome_by_tag(slave_tag);
    if (master && slave) {
        master->on_completed_action = slave->event_id;
    }
}

void event_manager_t::set_request_refusal_action(int master_tag, int slave_tag) {
    event_ph_t *master = find_event_by_tag(master_tag);
    event_ph_t* slave = find_outcome_by_tag(slave_tag);
    if (master && slave) {
        master->on_refusal_action = slave->event_id;
    }
}

void event_manager_t::set_request_too_late_action(int master_tag, int slave_tag) {
    event_ph_t *master = find_event_by_tag(master_tag);
    event_ph_t* slave = find_outcome_by_tag(slave_tag);
    if (master && slave) {
        master->on_too_late_action = slave->event_id;
    }
}

void event_manager_t::set_request_defeat_action(int master_tag, int slave_tag) {
    event_ph_t *master = find_event_by_tag(master_tag);
    event_ph_t* slave = find_outcome_by_tag(slave_tag);
    if (master && slave) {
        master->on_defeat_action = slave->event_id;
    }
}

void event_manager_t::editor_reindex_events() {
    auto& list = scenario_events_data().event_list;
    for (int i = 0; i < (int)list.size(); ++i) {
        list[i].event_id = i;
    }
    if (!list.empty()) {
        list.front().num_total_header = (int16_t)list.size();
    }
}

void event_manager_t::editor_ensure_header() {
    auto& list = scenario_events_data().event_list;
    if (list.empty()) {
        list.push_back({});
    }
    list.front().num_total_header = (int16_t)list.size();
}

int event_manager_t::editor_request_tag(int slot) {
    return 8000 + slot;
}

int event_manager_t::editor_request_event_id(int slot) {
    if (slot < 0 || slot >= event_manager_t::editor_request_slots) {
        return -1;
    }
    const int tag = editor_request_tag(slot);
    auto& list = scenario_events_data().event_list;
    for (int i = 1; i < (int)list.size(); ++i) {
        if (list[i].type == EVENT_TYPE_REQUEST && list[i].tag_id == tag) {
            return i;
        }
    }
    return -1;
}

void event_manager_t::editor_fill_from_event(const event_ph_t& e, editor_request* out) {
    out->year = e.time.year;
    out->resource = (e_resource)e.item.value;
    out->amount = e.amount.value;
    out->deadline_years = e.months_initial > 0 ? (e.months_initial + 11) / 12 : 0;
    out->kingdom = e.data.request.kingdom;
}

void event_manager_t::editor_apply_to_event(event_ph_t& e, const editor_request* in, int event_id, int tag_id) {
    e = event_ph_t{};
    e.type = EVENT_TYPE_REQUEST;
    e.event_id = event_id;
    e.tag_id = (uint16_t)tag_id;
    e.time.year = (int16_t)in->year;
    e.time.month = 0;
    e.item.value = (int16_t)in->resource;
    e.amount.value = (int16_t)in->amount;
    e.amount.f_fixed = (int16_t)in->amount;
    int months = in->deadline_years * 12;
    if (months < 1) {
        months = 12;
    }
    if (months > 255) {
        months = 255;
    }
    e.months_initial = (uint8_t)months;
    e.data.request.kingdom = in->kingdom;
    e.event_trigger_type = EVENT_TRIGGER_ONCE;
    e.sender_faction = EVENT_FACTION_REQUEST_FROM_PHARAOH;
    e.location_fields = { -1, -1, -1, -1 };
    e.on_completed_action = -1;
    e.on_refusal_action = -1;
    e.on_too_late_action = -1;
    e.on_defeat_action = -1;
    e.subtype = EVENT_SUBTYPE_GENERIC_REQUEST;
    e.city_id = -1;
}

void event_manager_t::clear_for_editor() {
    scenario_events_data().event_list.clear();
    scenario_events_data().event_list.push_back({});
    scenario_events_data().event_list.front().num_total_header = 1;
}

void event_manager_t::editor_request_get(int slot, editor_request *out) const {
    if (!out) {
        return;
    }
    memset(out, 0, sizeof(*out));
    const int eid = editor_request_event_id(slot);
    if (eid < 0) {
        return;
    }
    editor_fill_from_event(scenario_events_data().event_list[eid], out);
}

void event_manager_t::editor_request_save(int slot, const editor_request *in) {
    if (!in || slot < 0 || slot >= editor_request_slots) {
        return;
    }
    editor_ensure_header();
    auto& list = scenario_events_data().event_list;

    if (in->resource == RESOURCE_NONE || in->amount <= 0) {
        editor_request_delete(slot);
        return;
    }

    const int tag = editor_request_tag(slot);
    int eid = editor_request_event_id(slot);
    if (eid < 0) {
        if ((int)list.size() >= MAX_EVENTS) {
            return;
        }
        list.push_back({});
        eid = (int)list.size() - 1;
    }
    editor_apply_to_event(list[eid], in, eid, tag);
    editor_reindex_events();
}

void event_manager_t::editor_request_delete(int slot) {
    const int eid = editor_request_event_id(slot);
    if (eid < 0) {
        return;
    }
    auto& list = scenario_events_data().event_list;
    list.erase(list.begin() + eid);
    editor_ensure_header();
    editor_reindex_events();
}

void event_manager_t::execute_event(int tag) {
    auto it = std::find_if(scenario_events_data().event_list.begin(), scenario_events_data().event_list.end(),
      [tag](auto& p) { return p.tag_id == tag; });

    if (it == scenario_events_data().event_list.end()) {
        return;
    }

    process_event(it->event_id, false, -1);
}

void event_manager_t::set_request_location_fields(int tag, int16_t l1, int16_t l2, int16_t l3, int16_t l4) {
    auto it = std::find_if(scenario_events_data().event_list.begin(), scenario_events_data().event_list.end(),
      [tag](auto& p) { return p.tag_id == tag; });

    if (it != scenario_events_data().event_list.end()) {
        it->location_fields = { l1, l2, l3, l4 };
    }
}

void event_manager_t::set_request_reasons(int tag, uint16_t r1, uint16_t r2, uint16_t r3, uint16_t r4) {
    auto it = std::find_if(scenario_events_data().event_list.begin(), scenario_events_data().event_list.end(),
      [tag](auto& p) { return p.tag_id == tag; });

    if (it != scenario_events_data().event_list.end()) {
        it->reasons = { r1, r2, r3, r4 };
    }
}

void event_manager_t::set_request_param(int tag, pcstr name, int param) {
    auto it = std::find_if(scenario_events_data().event_list.begin(), scenario_events_data().event_list.end(),
      [tag](auto& p) { return p.tag_id == tag; });

    if (it != scenario_events_data().event_list.end()) {
        it->set_param(name, param);
    }
}

void event_manager_t::set_request_image(int tag, xstring image) {
    auto it = std::find_if(scenario_events_data().event_list.begin(), scenario_events_data().event_list.end(),
      [tag](auto& p) { return p.tag_id == tag; });

    if (it != scenario_events_data().event_list.end()) {
        it->image = image_desc::resolve(image);
    }
}

void event_manager_t::set_request_sender_faction(int tag, int8_t sender_faction) {
    auto it = std::find_if(scenario_events_data().event_list.begin(), scenario_events_data().event_list.end(),
      [tag](auto& p) { return p.tag_id == tag; });

    if (it != scenario_events_data().event_list.end()) {
        it->sender_faction = sender_faction;
    }
}

int16_t event_manager_t::events_count() {
    return scenario_events_data().event_list.size();
}

void event_manager_t::update_randomized_values(event_ph_t& event) {
    int seed = 1; // not sure what this is used for...
    randomize_event_fields((int16_t*)&event.item, &seed);
    randomize_event_fields((int16_t*)&event.amount, &seed);
    randomize_event_fields(event.location_fields.data(), &seed);
    randomize_event_fields(event.route_fields.data(), &seed);

    // some other unknown stuff also happens here.........
    random_generate_next();
    random_generate_next();
}

int event_ph_date::roll_year() const {
    if (year_max <= year_min) {
        return year_min;
    }
    random_generate_next();
    return year_min + random_short() % (year_max - year_min);
}

bool event_manager_t::uses_trade_city(e_event_type type) {
    switch (type) {
    case EVENT_TYPE_REQUEST:
    case EVENT_TYPE_SEA_TRADE_PROBLEM:
    case EVENT_TYPE_LAND_TRADE_PROBLEM:
    case EVENT_TYPE_WAGE_INCREASE:
    case EVENT_TYPE_WAGE_DECREASE:
    case EVENT_TYPE_DEMAND_INCREASE:
    case EVENT_TYPE_DEMAND_DECREASE:
    case EVENT_TYPE_REPUTATION_INCREASE:
    case EVENT_TYPE_REPUTATION_DECREASE:
    case EVENT_TYPE_CITY_STATUS_CHANGE:
    case EVENT_TYPE_MESSAGE:
    case EVENT_TYPE_GIFT_FROM_PHARAOH:
        return true;
    default:
        return false;
    }
}

void event_manager_t::inherit_route(event_ph_t& child, const event_ph_t& parent) {
    if (!uses_trade_city(child.type) || !uses_trade_city(parent.type)) {
        return;
    }
    const auto& [route, fixed, min, max] = child.location_fields;
    const int16_t parent_route = parent.location_fields[0];
    if (fixed < 0 && parent_route >= min && parent_route < max) {
        child.location_fields[0] = parent_route;
    }
}

void event_manager_t::rearm(event_ph_t& event) {
    event.event_state = e_event_state_initial;
    event.is_overdue = false;
    event.can_comply_dialog_shown = false;
    event.invasion_warnings_shown = 0;
    event.parent_id = -1;
    update_randomized_values(event);
    event.time.year = event.time.roll_year() + simtime().years_since_start();
}

event_ph_t* event_manager_t::create(const event_ph_t* master, const event_ph_t* parent,
  e_event_trigger_type trigger_type) {
    event_ph_t* child = add_event(parent->event_id);
    if (!child) {
        return nullptr;
    }
    const int16_t event_id = child->event_id;
    *child = *master;
    child->event_id = event_id;

    child->event_state = e_event_state_initial;
    child->event_trigger_type = trigger_type;

    update_randomized_values(*child);
    child->parent_id = parent->event_id;
    child->remember_cause(*parent);
    child->invasion_warnings_shown = 0;
    inherit_route(*child, *parent);

    const int delay = child->time.roll_year();
    const game_date_t now = simtime().date();
    const int month_abs = now.year * 12 + now.month + delay;
    child->time.year = month_abs / 12;
    child->time.month = month_abs % 12;
    child->quest_months_left = delay;
    return child;
}

// Out-of-range ids return nullptr: the list is a fixed-capacity svector, so indexing past size()
// reads stale events left by an earlier mission instead of failing.
const event_ph_t* event_manager_t::at(int id) const {
    if (id < 0 || id >= (int)scenario_events_data().event_list.size()) {
        return nullptr;
    }
    return &scenario_events_data().event_list[id];
}

event_ph_t* event_manager_t::at(int id) {
    if (id < 0 || id >= (int)scenario_events_data().event_list.size()) {
        return nullptr;
    }
    return &scenario_events_data().event_list[id];
}

bool event_manager_t::is_valid_event_index(int id) {
    if (id >= MAX_EVENTS || id >= events_count()) {
        return false;
    }
    return true;
}

int event_manager_t::event_city(const event_ph_t& event) {
    const int trade_route = event.location_fields[0];
    const bool has_route = event.type != EVENT_TYPE_INVASION && trade_route >= 0;
    return has_route ? empire().get_city_for_trade_route(trade_route) : event.city_id;
}

xstring event_manager_t::msg_text(int group_id, int index) {
    auto& data = scenario_events_data();
    return localization().text_from_message(group_id + index);
}

void event_manager_t::process_active_request(int id) {
    if (id < 0) {
        return;
    }

    auto& data = scenario_events_data();
    if (!is_valid_event_index(id)) {
        return;
    }

    event_ph_t &event = data.event_list[id];
    if (event.type != EVENT_TYPE_REQUEST) {
        return;
    }

    if (!event.is_active) {
        return;
    }

    e_event_action chain_action_next = EVENT_ACTION_COMPLETED;
    scenario_requests().handle(event, -1, chain_action_next);
}

// Fidelity default: the first building of the type. Enhanced: the first event.amount of them.
building* event_manager_t::destroy_disaster_buildings(e_building_type type, int amount, e_disaster_destroy_mode mode) {
    int want = 1;
    if (!!game_features::gameplay_change_disaster_events_use_amount && amount > 1) {
        want = amount;
    }

    svector<building_id, 256> candidates;
    for (int i = 1; i < MAX_BUILDINGS; ++i) {
        building *b = building_get(i);
        if (b->state == BUILDING_STATE_VALID && b->type == type) {
            if (candidates.full()) {
                break;
            }
            candidates.push_back(b->id);
        }
    }

    if (candidates.empty()) {
        return nullptr;
    }

    const int destroy_n = std::min<int>(want, (int)candidates.size());
    building *first = nullptr;
    for (int i = 0; i < destroy_n; ++i) {
        building *b = building_get(candidates[i]);
        if (!b || !b->is_valid()) {
            continue;
        }
        if (mode == e_disaster_destroy_mode::flood) {
            b->destroy_by_flooded();
        } else {
            b->destroy_by_collapse();
        }
        if (!first) {
            first = b;
        }
    }
    return first;
}

// OG city_disasters.c rules.
constexpr int DISASTER_HAPPINESS_LOSS = 15;
constexpr int DISASTER_TICKS_PER_AMOUNT = 816;
constexpr int HAILSTORM_ACTION_CREATED = 8;
constexpr int HAILSTORM_CHANCE_CREATED = 25;
constexpr int HAILSTORM_CHANCE_FIGHTER = 50;
constexpr int HAILSTORM_CHANCE_OTHER = 75;
constexpr int BLOOD_RIVER_MIN_AMOUNT = 3;
constexpr int BLOOD_RIVER_MAX_AMOUNT = 9;
constexpr int BLOOD_RIVER_RISK = 5000;
constexpr int BLOOD_RIVER_WATER_SUPPLY_PER_DISTANCE = 3;

bool event_manager_t::hailstorm_hits_as_fighter(figure* f) {
    if (f->is_soldier() || f->is_enemy() || f->is_boat()) {
        return true;
    }
    return f->type == FIGURE_CROCODILE || f->type == FIGURE_HYENA || f->type == FIGURE_HIPPO;
}

// OG city_disasters.c city_hailstorm_start: every figure dies on a roll of 0..99 <= its chance.
void event_manager_t::city_hailstorm_start() {
    int killed = 0;
    for (int id = 1; id < MAX_FIGURES; id++) {
        figure* f = figure_get(id);
        if (!f->is_valid()) {
            continue;
        }
        random_generate_next();
        const int roll = (uint16_t)random_short() % 100;
        int chance = HAILSTORM_CHANCE_OTHER;
        if (f->action_state == HAILSTORM_ACTION_CREATED) {
            chance = HAILSTORM_CHANCE_CREATED;
        } else if (hailstorm_hits_as_fighter(f)) {
            chance = HAILSTORM_CHANCE_FIGHTER;
        }
        if (roll <= chance && f->is_alive()) {
            f->kill();
            killed++;
        }
    }
    events::emit(event_sound_track{"plague_hailstorm"});
    city_houses().change_happiness(-DISASTER_HAPPINESS_LOSS);
    logs::info("[disaster] hailstorm killed=%d", killed);
}

int event_manager_t::nearest_water_distance(tile2i t, const std::vector<tile2i>& water, int limit) {
    int best = limit;
    for (const tile2i& w : water) {
        const int dx = t.x() - w.x();
        const int dy = t.y() - w.y();
        const int d = (int)std::sqrt((double)(dx * dx + dy * dy));
        best = std::min(best, d);
    }
    return best;
}

// OG city_disasters.c city_blood_river_start. The sweep countdown lives in the event's data slot.
bool event_manager_t::map_figure_chain_has(tile2i tile, int figure_id) {
    for (int id = map_figure_id_get(tile); id > 0; id = figure_get(id)->next_figure) {
        if (id == figure_id) {
            return true;
        }
    }
    return false;
}

void event_manager_t::city_blood_river_start(event_ph_t& event) {
    const int amount = std::clamp<int>(event.amount.value, BLOOD_RIVER_MIN_AMOUNT, BLOOD_RIVER_MAX_AMOUNT);
    const bool remake_disease = !!game_features::gameplay_change_remake_disease;
    const int limit = std::max(scenario().map.width, scenario().map.height);
    std::vector<tile2i> water;
    for (int y = 0; y < scenario().map.height; y++) {
        for (int x = 0; x < scenario().map.width; x++) {
            tile2i t(x, y);
            if (map_terrain_is(t, TERRAIN_WATER)) {
                water.push_back(t);
            }
        }
    }
    buildings_house_do([&](building_house* house) {
        if (!house->hsize()) {
            return;
        }
        auto& housed = house->runtime_data();
        const int distance
          = remake_disease ? nearest_water_distance(house->tile(), water, limit) : housed.water_distance;
        const int risk = BLOOD_RIVER_RISK / (distance + 1);
        if (remake_disease) {
            house->base.malaria_risk = (uint8_t)std::min<int>(255, house->base.malaria_risk + risk);
        } else {
            housed.malaria_risk = (uint16_t)std::min<int>(UINT16_MAX, housed.malaria_risk + risk);
            housed.disease_risk = (uint16_t)std::min<int>(UINT16_MAX, housed.disease_risk + risk);
        }
        const int water_supply_cap = distance * BLOOD_RIVER_WATER_SUPPLY_PER_DISTANCE;
        if (water_supply_cap < housed.water_supply) {
            housed.water_supply = (uint8_t)water_supply_cap;
        }
    });
    for (int id = 1; id < MAX_FIGURES; id++) {
        figure* f = figure_get(id);
        if (!f->is_valid() || f->type != FIGURE_FISHING_BOAT) {
            continue;
        }
        if (
          f->action_state == ACTION_1_FISHING_BOAT_GOING_TO_FISH || f->action_state == ACTION_2_FISHING_BOAT_FISHING) {
            f->wait_ticks = 0;
            f->advance_action(ACTION_5_FISHING_BOAT_RETURNING_WITH_FISH);
            f->destination_tile = f->source_tile;
            f->route_remove();
        }
    }
    for (int id = 1; id < MAX_FIGURES; id++) {
        figure* f = figure_get(id);
        if (f->is_valid() && f->type == FIGURE_FISHING_POINT) {
            f->map_figure_remove();
        }
    }
    event.data.sweep.total = (int16_t)(amount * DISASTER_TICKS_PER_AMOUNT);
    event.data.sweep.countdown = event.data.sweep.total;
    city_houses().change_happiness(-DISASTER_HAPPINESS_LOSS);
    logs::info("[disaster] blood river amount=%d sweep=%d", amount, event.data.sweep.countdown);
}

bool event_manager_t::blood_river_sweep_active() const {
    for (const event_ph_t& e : scenario_events_data().event_list) {
        if (e.type == EVENT_TYPE_BLOOD_RIVER && e.data.sweep.countdown > 0) {
            return true;
        }
    }
    return false;
}

event_ph_t event_manager_t::city_message_event(const event_ph_t& event, int city_id) {
    event_ph_t message_event = event;
    message_event.city_id = (int8_t)city_id;
    message_event.location_fields[0] = -1;
    return message_event;
}

void event_manager_t::process_event_distant_battle(const event_ph_t& event, int caller_event_id) {
    const int template_str = event.reasons[0];
    const int reason = event.reasons[1];
    message_manager().post_full(true, "message_distant_battle", &event, caller_event_id, PHRASE_distant_battle_title_P,
      template_str, reason, event.event_id, 0);

    distant_battles().init_distant_battle(event.amount.value);
    distant_battles().battle.city = event.city_id;
}

void event_manager_t::process_event_city_under_siege(const event_ph_t& event, int caller_event_id) {
    const int cityid = event_city(event);
    if (cityid < 0) {
        logs::debug("CITY_UNDER_SIEGE: no valid trade city found");
        return;
    }

    int months = event.months_initial > 0 ? event.months_initial : event.amount.value;
    if (months <= 0) {
        months = 12;
    }

    empire_city_handle city{ static_cast<uint8_t>(cityid) };
    city.set_under_siege((uint8_t)months);

    const event_ph_t copy_event = city_message_event(event, cityid);
    uint16_t reason = copy_event.first_reason();
    if (reason == 0xffff) {
        reason = PHRASE_trade_city_siege_no_reason_A;
    }

    message_manager().post_full(true, "message_template_general", &copy_event,
      caller_event_id >= 0 ? caller_event_id : event.event_id, PHRASE_trade_city_siege_title,
      PHRASE_trade_city_siege_announcement, reason, event.event_id, cityid);
}

// OG building_storage.c building_storage_store_anywhere: yards and, for food, granaries take up to
// what their settings accept. With count_only nothing is stored. Amounts in units (100 = 1 load).
int event_manager_t::gift_store_anywhere(e_resource resource, int amount, bool count_only) {
    int placed = 0;
    auto offer = [&](building_storage* s, int space) {
        if (amount - placed <= 0 || space <= 0) {
            return;
        }
        const int put = std::min(space, amount - placed);
        if (count_only) {
            placed += put;
            return;
        }
        const int rest = s->add_resource(resource, put, false);
        if (rest >= 0) {
            placed += put - rest;
        }
    };
    buildings_valid_do([&](building& b) {
        if (!b.has_road_access || b.num_workers <= 0) {
            return;
        }
        if (building_storage_yard* yard = b.dcast_storage_yard()) {
            const int target = yard->accepting_amount(resource) - yard->amount(resource);
            offer(yard, std::min(target, yard->freespace(resource)));
        } else if (building_granary* granary = b.dcast_granary()) {
            if (resource_is_food(resource)) {
                const int target = granary->accepting_amount(resource) - granary->amount(resource);
                offer(granary, std::min(target, granary->freespace()));
            }
        }
    });
    return placed;
}

// OG scenario_events.c gift_room: in loads; a money gift always fits.
int event_manager_t::gift_room(const event_ph_t& e) {
    if (e.item.value == RESOURCE_DEBEN) {
        return e.amount.value;
    }
    return gift_store_anywhere((e_resource)e.item.value, INT_MAX / 2, true) / 100;
}

void event_manager_t::gift_post(event_ph_t& e, int body_p, int body_c, city_message_gift gift) {
    const bool pharaoh = e.sender_faction != 0;
    message_manager().post_full(true, "message_template_gift", &e, e.parent_id,
      pharaoh ? PHRASE_gift_title_P : PHRASE_gift_title_C, pharaoh ? body_p : body_c,
      pharaoh ? PHRASE_gift_no_reason_P_A : PHRASE_gift_no_reason_C_A, e.event_id, 0, POPUP_MSG_NONE, gift);
}

// OG scenario_events.c gift_offer / gift_phrase: the buttons depend on how much of the gift fits.
void event_manager_t::gift_offer(event_ph_t& e, int room, bool last, e_gift_state offered, e_gift_state not_offered) {
    const int amount = e.amount.value;
    city_message_gift gift;
    int body_p;
    int body_c;
    if (room >= amount) {
        gift.buttons = GIFT_BUTTON_ACCEPT | GIFT_BUTTON_REFUSE;
        const bool deben = e.item.value == RESOURCE_DEBEN;
        body_p = deben ? PHRASE_gift_cash_granted_P : PHRASE_gift_granted_P;
        body_c = deben ? PHRASE_gift_cash_granted_C : PHRASE_gift_granted_C;
    } else if (amount / 2 <= room) {
        gift.buttons = GIFT_BUTTON_ACCEPT | GIFT_BUTTON_LATER | GIFT_BUTTON_REFUSE;
        body_p = last ? PHRASE_gift_last_chance_P : PHRASE_gift_partial_space_P;
        body_c = last ? PHRASE_gift_last_chance_C : PHRASE_gift_partial_space_C;
    } else {
        body_p = last ? PHRASE_gift_forfeited_P : PHRASE_gift_insufficient_space_P;
        body_c = last ? PHRASE_gift_forfeited_C : PHRASE_gift_insufficient_space_C;
    }
    gift_post(e, body_p, body_c, gift);
    e.event_state = (e_event_state)(gift.buttons ? offered : not_offered);
    logs::info("[gift] offer event=%d buttons=%d state=%d room=%d amount=%d", e.event_id, gift.buttons,
      (int)e.event_state, room, amount);
}

// OG scenario_events.c gift_finish.
void event_manager_t::gift_finish(event_ph_t& e) {
    city_message_gift gift;
    switch ((e_gift_state)e.event_state) {
    case GIFT_STATE_ACCEPTED:
        if (e.item.value == RESOURCE_DEBEN) {
            gift.delivered_amount = e.amount.value;
            city_finance().donate(e.amount.value);
            gift_post(e, PHRASE_gift_cash_accepted_P, PHRASE_gift_cash_accepted_C, gift);
        } else {
            const int stored = gift_store_anywhere((e_resource)e.item.value, e.amount.value * 100, false);
            gift.delivered_amount = stored / 100;
            gift_post(e, PHRASE_gift_accepted_P, PHRASE_gift_accepted_C, gift);
        }
        logs::info("[gift] accepted event=%d delivered=%d", e.event_id, gift.delivered_amount);
        scenario().events.process_event(e.on_completed_action, true, EVENT_ACTION_COMPLETED, e.event_id);
        break;

    case GIFT_STATE_REFUSED:
        gift_post(e, PHRASE_gift_refused_P, PHRASE_gift_refused_C, gift);
        logs::info("[gift] refused event=%d", e.event_id);
        scenario().events.process_event(e.on_refusal_action, true, EVENT_ACTION_REFUSED, e.event_id);
        break;

    case GIFT_STATE_TOO_LATE:
        gift_post(e, PHRASE_gift_forfeited_P, PHRASE_gift_forfeited_C, gift);
        logs::info("[gift] too late event=%d", e.event_id);
        scenario().events.process_event(e.on_too_late_action, true, EVENT_ACTION_TOOLATE, e.event_id);
        break;

    default:
        break;
    }
    e.event_state = (e_event_state)GIFT_STATE_DONE;
    e.is_active = false;
}

// OG scenario_events.c scenario_event_process_gift_from_pharaoh after the first offer.
void event_manager_t::process_gift(event_ph_t& e) {
    const e_gift_state state = (e_gift_state)e.event_state;
    if (state == GIFT_STATE_DONE) {
        return;
    }
    if (state == GIFT_STATE_ACCEPTED || state == GIFT_STATE_REFUSED || state == GIFT_STATE_TOO_LATE) {
        gift_finish(e);
        return;
    }
    if (!e.is_active) {
        return;
    }
    if (e.quest_months_left > 0) {
        e.quest_months_left--;
    }
    if (e.quest_months_left > 0) {
        return;
    }
    const int room = gift_room(e);
    if (state == GIFT_STATE_OFFER_AGAIN) {
        gift_offer(e, room, false, GIFT_STATE_OFFERED_AGAIN, GIFT_STATE_OFFER_LAST);
    } else if (state == GIFT_STATE_OFFER_LAST) {
        gift_offer(e, room, true, GIFT_STATE_OFFERED_LAST, GIFT_STATE_TOO_LATE);
    }
}

void event_manager_t::gift_start(event_ph_t& e) {
    e.is_active = true;
    e.event_state = (e_event_state)GIFT_STATE_NEW;
    const int amount = e.amount.value;
    const int room = gift_room(e);
    if (amount > room && amount / 2 > room) {
        e.quest_months_left = 1;
    }
    gift_offer(e, room, false, GIFT_STATE_OFFERED, GIFT_STATE_OFFER_AGAIN);
}

bool event_manager_t::gift_reply(int event_id, e_gift_button button) {
    event_ph_t* e = at(event_id);
    if (!e || e->type != EVENT_TYPE_GIFT_FROM_PHARAOH || !e->is_active) {
        return false;
    }
    const e_gift_state state = (e_gift_state)e->event_state;
    if (state != GIFT_STATE_OFFERED && state != GIFT_STATE_OFFERED_AGAIN && state != GIFT_STATE_OFFERED_LAST) {
        return false;
    }
    switch (button) {
    case GIFT_BUTTON_ACCEPT:
        e->event_state = (e_event_state)GIFT_STATE_ACCEPTED;
        process_gift(*e);
        break;
    case GIFT_BUTTON_REFUSE:
        e->event_state = (e_event_state)GIFT_STATE_REFUSED;
        process_gift(*e);
        break;
    case GIFT_BUTTON_LATER:
        if (state == GIFT_STATE_OFFERED) {
            e->event_state = (e_event_state)GIFT_STATE_OFFER_AGAIN;
            e->quest_months_left = 1;
        } else if (state == GIFT_STATE_OFFERED_AGAIN) {
            e->event_state = (e_event_state)GIFT_STATE_OFFER_LAST;
            e->quest_months_left = 1;
        } else {
            e->event_state = (e_event_state)GIFT_STATE_TOO_LATE;
            process_gift(*e);
        }
        break;
    }
    return true;
}

bool event_manager_t::fire_chain(int tag) {
    const auto& list = scenario_events_data().event_list;
    const auto find = [&](e_event_trigger_type trigger) {
        return std::find_if(list.begin(), list.end(),
          [&](const event_ph_t& e) { return e.tag_id == tag && e.event_trigger_type == trigger; });
    };
    auto it = find(EVENT_TRIGGER_ONLY_VIA_EVENT);
    if (it == list.end()) {
        it = find(EVENT_TRIGGER_ALREADY_FIRED);
    }
    if (it == list.end()) {
        return false;
    }
    // caller_event_id=0: header slot (always valid); used only for activation date math.
    process_event(it->event_id, true, EVENT_ACTION_NONE, 0);
    return true;
}

void event_manager_t::chain(const event_ph_t& master, const event_ph_t& cause, int outcome) {
    const bool is_request = master.type == EVENT_TYPE_REQUEST;
    event_ph_t* child = create(&master, &cause, is_request ? EVENT_TRIGGER_ACTIVATED_8 : EVENT_TRIGGER_ACTIVATED_12);
    if (!child) {
        return;
    }
    if (outcome == EVENT_ACTION_NONE) {
        event_reasons().explain(*child);
    } else {
        child->parent_phrase = event_reasons().phrase(cause, (e_event_action)outcome, *child);
    }
    if (child->type == EVENT_TYPE_INVASION && invasion_runs_og(*child) && child->quest_months_left == 0) {
        // OG scenario_event_chain: an undelayed invasion child is processed at once.
        process_invasion(*child);
    }
}

void event_manager_t::process_event(int id, bool via_event_trigger, int chain_action_parent, int caller_event_id) {
    if (id < 0) {
        return;
    }

    auto& data = scenario_events_data();
    if (!is_valid_event_index(id)) {
        return;
    }

    event_ph_t &event = data.event_list[id];

    if (event.type == EVENT_TYPE_NONE) {
        return;
    }

    assert(event.event_id == id);
    if (event.event_trigger_type == EVENT_TRIGGER_BY_FAVOUR_IN_USE) {
        return;
    }

    // Mid-save / pre-B14: burned ONLY_VIA facades revive so shared leaves can re-fire.
    if (event.event_trigger_type == EVENT_TRIGGER_ALREADY_FIRED) {
        if (!via_event_trigger) {
            return;
        }
        event.event_trigger_type = EVENT_TRIGGER_ONLY_VIA_EVENT;
    }

    if (event.event_trigger_type == EVENT_TRIGGER_ONLY_VIA_EVENT && !via_event_trigger) {
        return;
    }

    if (event.event_trigger_type != EVENT_TRIGGER_ONLY_VIA_EVENT && via_event_trigger) {
        return;
    }

    if (event.event_trigger_type == EVENT_TRIGGER_ONLY_VIA_EVENT) {
        // Clone-on-fire: keep the ONLY_VIA master as a reusable template (Iunet 1011 etc.).
        if (const event_ph_t* caller = at(caller_event_id)) {
            chain(event, *caller, chain_action_parent);
        }
        return;
    }

    if (event.type == EVENT_TYPE_INVASION && invasion_runs_og(event)) {
        return; // process_invasions() runs these every month
    }
    if (event.type == EVENT_TYPE_EARTHQUAKE) {
        return; // scenario_earthquake_process() runs these every tick
    }

    const game_date_t now = simtime().date();
    const bool activated_child = event.event_trigger_type == EVENT_TRIGGER_ACTIVATED_8
                              || event.event_trigger_type == EVENT_TRIGGER_ACTIVATED_12;
    const bool should_handle = !event.is_active && (activated_child ? !(now < event.date()) : event.date() == now);
    if (!(should_handle)) {
        return;
    }

    // ------ MAIN EVENT HANDLER
    e_event_action chain_action_next = EVENT_ACTION_COMPLETED; // default action to fire next (determined by handler)
    switch (event.type) {
    case EVENT_TYPE_REQUEST:
        scenario_requests().activate(event);
        // Outcomes fire later from scenario_request_handle — do not propagate now.
        chain_action_next = EVENT_ACTION_NONE;
        break;

    case EVENT_TYPE_INVASION:
        // Campaign invasions are JS-driven (start_foreign_army_invasion + bind tags).
        // Pak EVENT_TYPE_INVASION is intentionally a no-op here.
        chain_action_next = EVENT_ACTION_NONE;
        break;

    case EVENT_TYPE_REPUTATION_INCREASE:
        city_kingdome().change(event.amount.value);
        message_manager().post_full(true, "message_template_general", &event, caller_event_id,
          PHRASE_rating_change_title_I, PHRASE_rating_change_initial_announcement_I, PHRASE_rating_change_no_reason_I_A,
          id, 0, POPUP_MSG_KINGDOM);
        break;

    case EVENT_TYPE_SEA_TRADE_PROBLEM:
        // Same duration as random_events sea disruption.
        if (city_trade().has_sea_route()) {
            city_trade().start_sea_problems(48);
            message_manager().post_full(true, "message_sea_trade_problem", &event, caller_event_id,
              PHRASE_stormy_seas_title, PHRASE_stormy_seas_initial_announcement, PHRASE_stormy_seas_no_reason_A, id, 0);
        }
        break;

    case EVENT_TYPE_LAND_TRADE_PROBLEM:
        if (city_trade().has_land_route()) {
            city_trade().start_land_problems(48);
            if (scenario().climate == CLIMATE_DESERT) {
                message_manager().post_full(true, "message_land_trade_problem", &event, caller_event_id,
                  PHRASE_sandstorm_title, PHRASE_sandstorm_initial_announcement, PHRASE_sandstorm_no_reason_A, id, 0);
            } else {
                message_manager().post_full(true, "message_land_trade_problem", &event, caller_event_id,
                  PHRASE_landslide_title, PHRASE_landslide_initial_announcement, PHRASE_sandstorm_no_reason_A, id, 0);
            }
        }
        break;

    case EVENT_TYPE_WAGE_INCREASE:
        if (city_finance().change_wages_kingdome(event.amount.value)) {
            message_manager().post_full(true, "message_template_general", &event, caller_event_id,
              PHRASE_wage_change_title_I, PHRASE_wage_change_initial_announcement_I, PHRASE_wage_change_no_reason_I_A,
              id, 0, POPUP_MSG_WAGE);
        }
        break;

    case EVENT_TYPE_WAGE_DECREASE:
        if (city_finance().change_wages_kingdome(-event.amount.value)) {
            message_manager().post_full(true, "message_template_general", &event, caller_event_id,
              PHRASE_wage_change_title_D, PHRASE_wage_change_initial_announcement_D, PHRASE_wage_change_no_reason_D_A,
              id, 0, POPUP_MSG_WAGE);
        }
        break;

    case EVENT_TYPE_CONTAMINATED_WATER: {
        const int population = city_population().current;
        if (population > 200) {
            const int health_rate = city_health().value;
            int change = -25;
            if (health_rate > 80) {
                change = -50;
            } else if (health_rate > 60) {
                change = -40;
            }
            city_health().change(change);
        }
            message_manager().post_full(true, "message_template_general", &event, caller_event_id,
              PHRASE_bad_water_title, PHRASE_bad_water_initial_announcement, PHRASE_bad_water_no_reason_A, id, 0);
        }
        break;

    case EVENT_TYPE_DEMAND_INCREASE:
    case EVENT_TYPE_DEMAND_DECREASE: {
            const e_resource resource = (e_resource)event.item.value;
            const bool is_rise = (event.type == EVENT_TYPE_DEMAND_INCREASE);
            const auto change_limit = [&](const empire_city& city) {
                auto& route = empire().get_route(city.route_id);
                return is_rise ? route.increase_limit(resource) : route.decrease_limit(resource);
            };
            int touched_city_id = 0;
            const int city_id = event_city(event);
            if (city_id < 0 && event.location_fields[0] >= 0) {
                break;
            }
            if (const empire_city* city = empire().city(city_id)) {
                if (city->route_id <= 0 || !change_limit(*city) || !city->is_open) {
                    break;
                }
                touched_city_id = city->name_id;
            } else {
                for (const empire_city& open_city : empire().get_cities()) {
                    if (!open_city.in_use || !open_city.is_open || open_city.route_id <= 0) {
                        continue;
                    }
                    if (!open_city.buys_resource[resource] && !open_city.sells_resource[resource]) {
                        continue;
                    }
                    if (change_limit(open_city) && !touched_city_id) {
                        touched_city_id = open_city.name_id;
                    }
                }
            }
            if (is_rise) {
                message_manager().post_full(true, "message_template_general", &event, caller_event_id,
                  PHRASE_demand_change_title_I, PHRASE_demand_change_initial_announcement_I,
                  PHRASE_demand_change_no_reason_I_A, id, touched_city_id, POPUP_MSG_TRADE_LEVEL);
            } else {
                message_manager().post_full(true, "message_template_general", &event, caller_event_id,
                  PHRASE_demand_change_title_D, PHRASE_demand_change_initial_announcement_D,
                  PHRASE_demand_change_no_reason_D_A, id, touched_city_id, POPUP_MSG_TRADE_LEVEL);
            }
        }
        break;

    case EVENT_TYPE_PRICE_INCREASE:
    case EVENT_TYPE_PRICE_DECREASE: {
            const e_resource resource = (e_resource)event.item.value;
            const int amount = event.amount.value;
            const bool is_rise = (event.type == EVENT_TYPE_PRICE_INCREASE);
            if (trade_prices().change(resource, is_rise ? amount : -amount)) {
                if (is_rise) {
                    message_manager().post_full(true, "message_template_general", &event, caller_event_id,
                      PHRASE_price_change_title_I, PHRASE_price_change_initial_announcement_I,
                      PHRASE_price_change_no_reason_I_A, id, 0, POPUP_MSG_PRICE);
                } else {
                    message_manager().post_full(true, "message_template_general", &event, caller_event_id,
                      PHRASE_price_change_title_D, PHRASE_price_change_initial_announcement_D,
                      PHRASE_price_change_no_reason_D_A, id, 0, POPUP_MSG_PRICE);
                }
            }
        }
        break;

    case EVENT_TYPE_GOLD_MINE_COLLAPSE: {
            building *b = destroy_disaster_buildings(BUILDING_GOLD_MINE, event.amount.value,
                                                     e_disaster_destroy_mode::collapse);
            if (b) {
                message_manager().post_full(true, "message_template_general", &event, caller_event_id,
                  PHRASE_goldmine_cavein_title, PHRASE_goldmine_cavein_initial_announcement,
                  PHRASE_goldmine_cavein_no_reason_A, id, b->tile.grid_offset());
            }
        }
        break;

    case EVENT_TYPE_CLAY_PIT_FLOOD: {
            // Fidelity: rubble one working pit. Feature: up to event.amount distinct pits.
            building *b = destroy_disaster_buildings(BUILDING_CLAY_PIT, event.amount.value,
                                                     e_disaster_destroy_mode::flood);
            if (b) {
                messages::popup("message_tutorial_flooded_clay_pit", 0, b->tile.grid_offset());
            }
        }
        break;

    case EVENT_TYPE_FAILED_FLOOD:
        // OG floods.c floods_worsen_next_quality: -30..-100 in steps of 10, not a forced 0.
        floods().adjust_next_quality((-3 - anti_scum_random_15bit() % 8) * 10);
        message_manager().post_full(true, "message_template_general", &event, caller_event_id, PHRASE_flood_fails_title,
          PHRASE_flood_fails_initial_announcement, PHRASE_flood_fails_no_reason_A, id, 0, POPUP_MSG_FLOOD);
        break;

    case EVENT_TYPE_PERFECT_FLOOD:
        floods().adjust_next_quality((anti_scum_random_15bit() % 8 + 3) * 10);
        message_manager().post_full(true, "message_template_general", &event, caller_event_id,
          PHRASE_perfect_flood_title, PHRASE_perfect_flood_initial_announcement, PHRASE_perfect_flood_no_reason_A, id,
          0, POPUP_MSG_FLOOD);
        break;

    case EVENT_TYPE_FOREIGN_ARMY_ATTACK_WARNING: {
            const bool bedouin = event.item.value == EVENT_INVADER_BEDUINS;
            const invader_phrases_t& phrases = invader_phrases(bedouin ? EVENT_INVADER_BEDUINS : EVENT_INVADER_ENEMY);
            const int announcement = event.reasons[0] ? event.reasons[0] : phrases.warnings[0];
            const int reason = event.reasons[1] ? event.reasons[1] : phrases.no_reason;
            message_manager().post_full(true, "message_template_general", &event, caller_event_id, phrases.title,
              announcement, reason, id, 0);
        }
        break;

    case EVENT_TYPE_MUMMY: {
        das_vm().script_call("start_mummy_plague", {bvariant((int32_t)event.amount.value)});
        messages::popup("message_mummy_attacks", 0, 0);
        }
        break;

    case EVENT_TYPE_DISTANT_BATTLE_WON:
        message_manager().post_full(true, "message_template_distant_battle_won", &event, caller_event_id,
          PHRASE_battle_won_title, PHRASE_battle_won_initial_announcement, PHRASE_battle_won_reason_A, id, 0);
        break;

    case EVENT_TYPE_DISTANT_BATTLE:{
        process_event_distant_battle(event, caller_event_id);
        }
        break;

    case EVENT_TYPE_REPUTATION_DECREASE:
        city_kingdome().change(-event.amount.value);
        message_manager().post_full(true, "message_template_general", &event, caller_event_id,
          PHRASE_rating_change_title_D, PHRASE_rating_change_initial_announcement_D, PHRASE_rating_change_no_reason_D_A,
          id, 0);
        break;

    case EVENT_TYPE_CITY_STATUS_CHANGE: {
        const int city_id = event_city(event);
        empire_city* city = empire().city(city_id);
        if (!city || !city->in_use) {
            logs::debug("EVENT_TYPE_CITY_STATUS_CHANGE: no city for route=%d id=%d subtype=%d",
              (int)event.location_fields[0], (int)event.city_id, (int)event.subtype);
            break;
        }

        const event_ph_t city_event = city_message_event(event, city_id);
        switch (event.subtype) {
        case EVENT_SUBTYPE_CITY_FELL_TO_ENEMY:
            // Pak CITY_STATUS subtype=0 — Egyptian city falls (Buhen troops refuse/defeat
            // chains i=34 Dahshur / i=36 Enkomi). OG keeps the route open: only the type changes.
            if (!city->change_type(EVENT_SUBTYPE_CITY_FELL_TO_ENEMY)) {
                break;
            }
            if (full_empire_object* full = empire().ref_full_object(city->empire_object_id)) {
                full->city_type = city->type;
            }
            message_manager().post_full(true, "message_template_city_fell_to_enemy", &city_event, caller_event_id,
              PHRASE_eg_city_falls_title, PHRASE_eg_city_falls_initial_announcement, PHRASE_eg_city_falls_no_reason_A,
              id, city->name_id);
            break;

        case EVENT_SUBTYPE_FOREIGN_CITY_CONQUERED:
            // Pak uses CITY_STATUS subtype=1 as "foreign city conquered" (e.g. Abu y6 Selima).
            // OG: a city that is not foreign is left alone and nothing is posted.
            if (!city->change_type(EVENT_SUBTYPE_FOREIGN_CITY_CONQUERED)) {
                break;
            }
            if (full_empire_object* full = empire().ref_full_object(city->empire_object_id)) {
                full->city_type = city->type;
            }
            message_manager().post_full(true, "message_template_foreign_city_conquered", &city_event, caller_event_id,
              PHRASE_foreign_city_conquered_title, PHRASE_foreign_city_conquered_initial_announcement,
              PHRASE_foreign_city_conquered_no_reason_A, id, city->name_id);
            break;

        case EVENT_SUBTYPE_NEW_TRADE_ROUTE:
            if (!city->change_type(EVENT_SUBTYPE_NEW_TRADE_ROUTE)) {
                break;
            }
            if (full_empire_object* full = empire().ref_full_object(city->empire_object_id)) {
                full->city_type = city->type;
            }
            message_manager().post_full(true, "message_template_general", &city_event, caller_event_id,
              PHRASE_route_opened_title, PHRASE_route_opened_initial_announcement, PHRASE_route_opened_no_reason_A, id,
              city->name_id);
            break;

        case EVENT_SUBTYPE_LOST_TRADE_ROUTE:
            // Close the route only — do not demote type / wipe sells-buys (temporary loss).
            city->is_open = false;
            if (full_empire_object* full = empire().ref_full_object(city->empire_object_id)) {
                full->trade_route_open = 0;
            }
            message_manager().post_full(true, "message_template_general", &city_event, caller_event_id,
              PHRASE_route_closed_title, PHRASE_route_closed_initial_announcement, PHRASE_route_closed_no_reason_A, id,
              city->name_id);
            break;

        case EVENT_SUBTYPE_CITY_UNDER_SIEGE:
            process_event_city_under_siege(event, caller_event_id);
            break;

        default:
            logs::debug("EVENT_TYPE_CITY_STATUS_CHANGE: unhandled subtype=%d city=%d", (int)event.subtype, city_id);
            break;
        }
        }
        break;

    case EVENT_TYPE_MESSAGE: {
        // Prefer event.reasons[] (pak / JS); else OG subtype no_reason_A (phrase 149 + 4 * subtype).
        auto message_phrase = [&](uint16_t fallback) -> int {
            const uint16_t r = event.first_reason();
            return (r != 0xffff) ? (int)r : (int)fallback;
        };
        switch (event.subtype) {
        case EVENT_SUBTYPE_CITY_UNDER_SIEGE:
            process_event_city_under_siege(event, caller_event_id);
            break;

        case EVENT_SUBTYPE_MSG_CITY_SAVED:
            message_manager().post_full(true, "message_template_city_saved", &event, caller_event_id,
              PHRASE_eg_city_saved_title, PHRASE_eg_city_saved_initial_announcement,
              message_phrase(PHRASE_eg_city_saved_no_reason_A), id, 0);
            break;

        case EVENT_SUBTYPE_MSG_BATTLE_WON:
            message_manager().post_full(true, "message_template_distant_battle_won", &event, caller_event_id,
              PHRASE_battle_won_title, PHRASE_battle_won_initial_announcement,
              message_phrase(PHRASE_battle_won_no_reason_A), id, 0);
            break;

        case EVENT_SUBTYPE_MSG_DISTANT_BATTLE_LOST:
            message_manager().post_full(true, "message_template_general", &event, caller_event_id,
              PHRASE_battle_lost_title, PHRASE_battle_lost_initial_announcement,
              message_phrase(PHRASE_battle_lost_no_reason_A), id, 0);
            break;

        case EVENT_SUBTYPE_MSG_ACKNOWLEDGEMENT:
            message_manager().post_full(true, "message_template_general", &event, caller_event_id,
              PHRASE_acknowledgement_title, PHRASE_acknowledgement_initial_announcement,
              message_phrase(PHRASE_acknowledgement_no_reason_A), id, 0);
            break;

        default:
            logs::debug("EVENT_TYPE_MESSAGE: unhandled subtype=%d city=%d",
                (int)event.subtype, (int)event.city_id);
            break;
        }
        break;
    }
    case EVENT_TYPE_LOCUSTS:
        das_vm().script_call("start_locust_plague");
        messages::popup("message_plague_of_locusts", 0, 0);
        break;

    case EVENT_TYPE_CRIME_WAVE:
        das_vm().script_call("start_crime_wave", {bvariant((int32_t)event.amount.value)});
        break;
    case EVENT_TYPE_FROGS:
        das_vm().script_call("start_frog_plague", {bvariant((int32_t)event.amount.value)});
        messages::popup("message_plague_of_frogs", 0, 0);
        break;

    case EVENT_TYPE_HAILSTORM:
        messages::popup("message_hailstorm", 0, 0);
        city_hailstorm_start();
        break;

    case EVENT_TYPE_BLOOD_RIVER:
        city_blood_river_start(event);
        messages::popup("message_river_of_blood", 0, 0);
        break;

    case EVENT_TYPE_GIFT_FROM_PHARAOH:
        gift_start(event);
        // Outcomes fire from the reply (gift_finish), not now.
        chain_action_next = EVENT_ACTION_NONE;
        break;
    }

    // propagate trigger events
    switch (chain_action_next) {
    case EVENT_ACTION_COMPLETED:
        process_event(event.on_completed_action, true, EVENT_ACTION_COMPLETED, id);
        break;

    case EVENT_ACTION_REFUSED:
        process_event(event.on_refusal_action, true, EVENT_ACTION_REFUSED, id);
        break;

    case EVENT_ACTION_TOOLATE:
        process_event(event.on_too_late_action, true, EVENT_ACTION_TOOLATE, id);
        break;

    case EVENT_ACTION_DEFEAT:
        process_event(event.on_defeat_action, true, EVENT_ACTION_DEFEAT, id);
        break;
    }

    // disable if already done
    if (event.event_trigger_type == EVENT_TRIGGER_ONCE
     || event.event_trigger_type == EVENT_TRIGGER_ACTIVATED_8
     || event.event_trigger_type == EVENT_TRIGGER_ACTIVATED_12) {
        event.event_trigger_type = EVENT_TRIGGER_ALREADY_FIRED;
    } else if (event.event_trigger_type == EVENT_TRIGGER_RECURRING && !event.is_active) {
        event.event_state = e_event_state_already_fired;
    }
}

namespace {

// OG scenario_rules.c invasion_warnings: [0] = the announcement in the event's own month,
// then the reminders at 24 / 12 / 6 / 1 months before the attack.
struct invasion_warning_rule {
    int months_left;
    xstring message[EVENT_INVADER_MAX - EVENT_INVADER_ENEMY];
};

const invasion_warning_rule *invasion_warning_rules() {
    static const invasion_warning_rule rules[] = {
        {0, {"message_invasion_enemy_far", "message_invasion_egypt_far", "message_enemies_at_the_door", "message_invasion_enemy_far"}},
        {24, {"message_invasion_enemy_far", "message_invasion_egypt_far", "message_enemies_at_the_door", "message_invasion_enemy_far"}},
        {12, {"message_wrath_of_the_emperor", "message_invasion_egypt_mid", "message_enemies_closing", "message_wrath_of_the_emperor"}},
        {6, {"message_invasion_enemy_near", "message_invasion_egypt_near", "message_distant_battle", "message_invasion_enemy_near"}},
        {1, {"message_invasion_enemy_near", "message_invasion_egypt_near", "message_distant_battle", "message_invasion_enemy_near"}},
    };
    return rules;
}
constexpr int invasion_warning_count = 5;
constexpr int invasion_bribe_kingdom = 15;

int months_since_event_date(const event_ph_t &e) {
    const game_date_t now = simtime().date();
    return (now.year - e.time.year) * 12 + now.month - e.time.month;
}

bool invasion_fired(const event_ph_t &e) {
    return e.event_state == e_event_state_already_fired;
}

bool invasion_parent_by_favour(const event_ph_t &e) {
    const event_ph_t* parent = scenario().events.at(e.parent_id);
    if (!parent || parent == &e) {
        return false;
    }
    return is_favour_trigger(parent->event_trigger_type);
}

// OG scenario_events.c invasion_warning_for: a reminder by months left, else the announcement in the event's month.
int invasion_warning_for(int months_since, int months_left) {
    const invasion_warning_rule *rules = invasion_warning_rules();
    for (int w = 1; w < invasion_warning_count; w++) {
        if (rules[w].months_left == months_left) {
            return w;
        }
    }
    if (months_since != 0 || months_left <= 1) {
        return -1;
    }
    return 0;
}

void post_invasion_warning(const event_ph_t &e, int w, bool popup) {
    const int invader = std::clamp<int>(e.item.value, EVENT_INVADER_ENEMY, EVENT_INVADER_BEDUINS);
    const invader_phrases_t& phrases = invader_phrases(invader);
    const int text = invasion_parent_by_favour(e) ? phrases.low_kingdom : phrases.no_reason;
    message_manager().post_full(popup, invasion_warning_rules()[w].message[invader - EVENT_INVADER_ENEMY], &e,
      e.parent_id, phrases.title, phrases.warnings[w], text, e.event_id, 0);
    const int months_left = w ? invasion_warning_rules()[w].months_left : e.months_initial;
    events::emit(event_invasion_warning{e.event_id, e.amount.value, months_left, e.location_fields[0]});
}

bool invasion_has_formation(int event_id) {
    for (int i = 1; i < MAX_FORMATIONS; i++) {
        const formation* m = formations().get(i);
        if (m->in_use && !m->own_batalion && !m->is_herd && m->invasion_id == event_id) {
            return true;
        }
    }
    return false;
}

// OG invasion.c invasion_land_point / invasion_sea_point: route 1..8 = land point, 9..16 = sea point, 0 = random land.
void invasion_set_entry(invasion_opts_t &opts, int route, bool bedouin) {
    if (route >= MAX_INVASION_POINTS_LAND + 1 && !bedouin) {
        opts.via_sea = true;
        opts.sea_point_index = (int8_t)(route - MAX_INVASION_POINTS_LAND - 1);
        return;
    }
    if (route <= 0) {
        return; // random land point inside scenario_invasion_start
    }
    const auto& lands = scenario().invasion_points_land;
    const auto& seas = scenario().invasion_points_sea;
    auto point_at = [&](int i) -> tile2i {
        if (i < MAX_INVASION_POINTS_LAND) {
            return i < (int)lands.size() ? lands[i] : tile2i::invalid;
        }
        i -= MAX_INVASION_POINTS_LAND;
        return i < (int)seas.size() ? seas[i] : tile2i::invalid;
    };
    int index = std::min(route - 1, MAX_INVASION_POINTS_LAND + MAX_INVASION_POINTS_SEA - 1);
    for (int tries = 0; tries < MAX_INVASION_POINTS_LAND; tries++) {
        if (point_at(index).valid()) {
            break;
        }
        if (++index >= MAX_INVASION_POINTS_LAND) {
            index = 0;
        }
    }
    if (point_at(index).valid()) {
        opts.invasion_point = point_at(index);
    }
}

} // namespace

// OG event_helpers.c scenario_event_is_running: chain templates and favour masters never run on the calendar.
bool scenario_invasion_is_running(const event_ph_t& e) {
    switch (e.event_trigger_type) {
    case EVENT_TRIGGER_ONLY_VIA_EVENT:
    case EVENT_TRIGGER_BY_FAVOUR:
    case EVENT_TRIGGER_BY_FAVOUR_IN_USE:
        return false;
    default:
        break;
    }
    const int months = months_since_event_date(e);
    return months >= 0 && months <= e.months_initial;
}

// OG event_helpers.c scenario_event_months_left.
int scenario_invasion_months_left(const event_ph_t& e) {
    return e.months_initial - months_since_event_date(e);
}

// OG scenario_events.c invasion_attack.
void event_manager_t::invasion_attack(event_ph_t& e) {
    const invader_phrases_t& phrases = invader_phrases(e.item.value);
    const bool bedouin = e.item.value == EVENT_INVADER_BEDUINS;

    invasion_opts_t opts;
    opts.mode = ATTACK_TYPE_ENEMIES;
    switch (e.item.value) {
    case EVENT_INVADER_ENEMY:
        opts.enemy_type = scenario().enemy_id;
        break;
    case EVENT_INVADER_EGYPT:
    case EVENT_INVADER_PHARAOH:
        opts.enemy_type = ENEMY_12_EGYPTIAN;
        break;
    case EVENT_INVADER_BEDUINS:
        opts.enemy_type = ENEMY_13_BEDOUIN;
        break;
    default:
        opts.enemy_type = ENEMY_14_BARBARIAN;
        break;
    }
    opts.size = e.amount.value;
    opts.invasion_id = e.event_id;
    opts.attack_type = formation_attack_from_event_target(e.invasion_attack_target);
    opts.warships = e.phrase_var;
    opts.announce = false;
    invasion_set_entry(opts, e.location_fields[0], bedouin);

    e.is_active = true;
    const int seq = invasions().start(opts);
    e.event_state = e_event_state_already_fired;
    logs::info("[invasion-event] attack event=%d invader=%d size=%d route=%d seq=%d", e.event_id, e.item.value,
               e.amount.value, e.location_fields[0], seq);
    if (seq) {
        scenario_invasion_post_attack_alert(e, seq);
    } else {
        e.is_active = false;
    }
    const event_ph_t* next = scenario().events.at(e.on_completed_action);
    if (next && next->type != EVENT_TYPE_NONE) {
        scenario().events.chain(*next, e, EVENT_ACTION_COMPLETED);
    }
}

void scenario_invasion_post_attack_alert(const event_ph_t &e, int invasion_sequence) {
    const invader_phrases_t& phrases = invader_phrases(e.item.value);
    message_manager().post_full(true, "message_attack_alert", &e, e.parent_id, phrases.title, phrases.city_attacked,
      invasion_parent_by_favour(e) ? phrases.low_kingdom : phrases.no_reason, invasion_sequence, 0);
}

int scenario_invasion_post_warning(const event_ph_t &e, int months_since) {
    const int w = invasion_warning_for(months_since, e.months_initial - months_since);
    if (w >= 0) {
        post_invasion_warning(e, w, months_since == 0);
    }
    return w;
}

void scenario_invasion_landing_message(int invasion_id, tile2i tile, int invasion_sequence) {
    if (invasion_id < 0 || !scenario().events.is_valid_event_index(invasion_id)) {
        return;
    }
    const event_ph_t* e = scenario().events.at(invasion_id);
    if (!e || e->type != EVENT_TYPE_INVASION) {
        return;
    }
    const invader_phrases_t& phrases = invader_phrases(e->item.value);
    if (phrases.disembarked < 0) {
        return;
    }
    const int text = invasion_parent_by_favour(*e) ? phrases.low_kingdom : phrases.no_reason;
    message_manager().post_full(true, "message_attack_alert", e, e->parent_id, phrases.title, phrases.disembarked, text,
      invasion_sequence, tile.grid_offset());
}

// OG scenario_events.c scenario_event_process_invasion.
void event_manager_t::process_invasion(event_ph_t &e) {
    if (invasion_fired(e) || !scenario_invasion_is_running(e)) {
        return;
    }

    if (invasion_parent_by_favour(e) && city_kingdome().rating >= invasion_bribe_kingdom) {
        messages::popup("message_attack_called_off", 0, 0);
        e.is_active = false;
        e.event_state = e_event_state_already_fired;
        logs::info("[invasion-event] called off event=%d rating=%d", e.event_id, city_kingdome().rating);
        return;
    }

    const int months_left = scenario_invasion_months_left(e);
    if (months_left == 0) {
        invasion_attack(e);
        return;
    }

    const int months_since = months_since_event_date(e);
    const int w = invasion_warning_for(months_since, months_left);
    if (w < 0) {
        return;
    }
    const uint8_t shown = (uint8_t)(1 << w);
    if (e.invasion_warnings_shown & shown) {
        return;
    }
    e.invasion_warnings_shown |= shown;
    post_invasion_warning(e, w, months_since == 0);
    logs::info("[invasion-event] warning event=%d months_left=%d slot=%d", e.event_id, months_left, w);
}

bool event_manager_t::any_invasion_running() const {
    for (const event_ph_t& e : scenario_events_data().event_list) {
        if (e.type == EVENT_TYPE_INVASION && scenario_invasion_is_running(e)) {
            return true;
        }
    }
    return false;
}

// OG figure_phrase_city_weights: the first invasion triggered by favour, once fired.
bool event_manager_t::favour_invasion_fired() const {
    for (const event_ph_t& e : scenario_events_data().event_list) {
        const int flags = e.event_trigger_type;
        if (e.type == EVENT_TYPE_INVASION && (flags & EVENT_TRIGGER_BY_FAVOUR)) {
            return (flags & EVENT_TRIGGER_ALREADY_FIRED) != 0;
        }
    }
    return false;
}

bool event_manager_t::invasion_runs_og(const event_ph_t& e) {
    if (scenario().meta.runs_invasions) {
        return true;
    }
    const event_ph_t* p = &e;
    for (int depth = 0; p && depth < MAX_EVENTS; depth++) {
        if (is_favour_trigger(p->event_trigger_type)) {
            return true;
        }
        if (p->parent_id == p->event_id) {
            break;
        }
        p = at(p->parent_id);
    }
    return false;
}

void event_manager_t::update_kingdom_favour() {
    if (city_kingdome().rating != 0) {
        return;
    }
    auto& events = scenario_events_data().event_list;
    auto master = std::find_if(events.begin(), events.end(),
      [](const event_ph_t& e) { return e.type == EVENT_TYPE_INVASION && is_favour_trigger(e.event_trigger_type); });
    if (master == events.end() || master->event_trigger_type == EVENT_TRIGGER_BY_FAVOUR_IN_USE) {
        return;
    }

    const int master_id = master->event_id;
    master->time = {0, master->time.month, 0, 0};
    if (event_ph_t* child = create(&*master, &*master, EVENT_TRIGGER_ACTIVATED_12)) {
        logs::info("[invasion-event] favour army event=%d from=%d amount=%d", child->event_id, master_id,
          child->amount.value);
        process_invasion(*child);
    }

    event_ph_t& spent = events[master_id];
    spent.is_active = false;
    spent.event_trigger_type = EVENT_TRIGGER_BY_FAVOUR_IN_USE;
    spent.time.month = 12;
}

void event_manager_t::process_invasions() {
    for (int i = 0; i < events_count(); i++) {
        event_ph_t& e = scenario_events_data().event_list[i];
        if (e.type != EVENT_TYPE_INVASION || !invasion_runs_og(e)) {
            continue;
        }
        // OG formation.c: the event stops being active once its last enemy formation is gone; a sea invasion has
        // none until its transports land.
        if (e.is_active && invasion_fired(e) && !invasion_has_formation(e.event_id)
            && !enemy_transport_of_invasion_exists(e.event_id)) {
            e.is_active = false;
        }
        process_invasion(e);
        if (!invasion_fired(e) || e.is_active) {
            continue;
        }
        if (e.event_trigger_type == EVENT_TRIGGER_RECURRING) {
            rearm(e);
        } else if (is_disposable(e) && !is_favour_trigger(e.event_trigger_type)) {
            e.event_trigger_type = EVENT_TRIGGER_ALREADY_FIRED;
        }
    }
}

void event_manager_t::update_tick() {
    for (event_ph_t& e : scenario_events_data().event_list) {
        if (e.type == EVENT_TYPE_BLOOD_RIVER && e.data.sweep.countdown > 0 && --e.data.sweep.countdown == 0) {
            for (int id = 1; id < MAX_FIGURES; id++) {
                figure* f = figure_get(id);
                if (f->is_valid() && f->type == FIGURE_FISHING_POINT && !map_figure_chain_has(f->tile, id)) {
                    f->map_figure_add();
                }
            }
        }
    }
}

void event_manager_t::process_events() {
    auto& data = scenario_events_data();

    // OG runs each event's processor once a month: what is already running goes first, so an
    // event started this month waits for the next one.
    const int running = events_count();
    for (int i = 0; i < running; i++) {
        process_active_request(i);
        if (data.event_list[i].type == EVENT_TYPE_GIFT_FROM_PHARAOH) {
            process_gift(data.event_list[i]);
        }
    }

    for (int i = 0; i < events_count(); i++) {
        process_event(i, false, -1);
    }

    for (event_ph_t& event : data.event_list) {
        if (event.event_trigger_type == EVENT_TRIGGER_RECURRING && !event.is_active
            && event.event_state != e_event_state_initial) {
            rearm(event);
        }
    }

    // OG event_manager.c scenario_events_rearm: a spent favour event can be sent again after its 12 months.
    for (event_ph_t& event : data.event_list) {
        if (event.event_trigger_type != EVENT_TRIGGER_BY_FAVOUR_IN_USE || event.is_active) {
            continue;
        }
        if (--event.time.month <= 0) {
            event.event_trigger_type = EVENT_TRIGGER_BY_FAVOUR;
            event.event_state = e_event_state_initial;
            event.invasion_warnings_shown = 0;
            event.parent_id = -1;
            event.time.month = 0;
        }
    }
}

class scenario_event_manager_system : public sim_system {
public:
    const char* name() const override { return "scenario_event_manager"; }
    void on_reset() override {}
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_random_events, SIM_PHASE_MONTH, [](int) { scenario().events.process_random_events(); }});
        schedule.add({sim_step_invasions, SIM_PHASE_MONTH, [](int) { scenario().events.process_invasions(); }});
        schedule.add({sim_step_scenario_events, SIM_PHASE_MONTH, [](int) { scenario().events.process_events(); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_scenario_event_manager_system) {
    static scenario_event_manager_system system;
    g_simulation.register_system(&system);
}
