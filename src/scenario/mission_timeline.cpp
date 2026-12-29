#include "scenario/mission_timeline.h"

#include "city/city_message.h"
#include "core/bstring.h"
#include "core/log.h"
#include "core/random.h"
#include "empire/empire.h"
#include "game/session.h"
#include "scenario/event_reasons.h"
#include "scenario/scenario_invasion.h"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <string>

e_event_trigger_type mission_scenario_event_t::trigger() const {
    if (spent) {
        return EVENT_TRIGGER_ALREADY_FIRED;
    }
    if (by_favour) {
        return EVENT_TRIGGER_BY_FAVOUR;
    }
    if (recurring) {
        return EVENT_TRIGGER_RECURRING;
    }
    return dated() ? EVENT_TRIGGER_ONCE : EVENT_TRIGGER_ONLY_VIA_EVENT;
}

event_ph_date mission_scenario_event_t::date() const {
    const bool chained = !dated() && !recurring;
    const int fixed = chained ? delay : year;
    const vec2i range = chained ? delay_range : year_range;
    const vec2i years = range.x >= 0 ? range : vec2i{fixed, fixed};
    return {(int16_t)years.x, (int16_t)month, (int16_t)years.x, (int16_t)years.y};
}

bool mission_scenario_event_t::lacks_amount() const {
    switch (event) {
    case EVENT_TYPE_REQUEST:
    case EVENT_TYPE_GIFT_FROM_PHARAOH:
    case EVENT_TYPE_REPUTATION_INCREASE:
    case EVENT_TYPE_REPUTATION_DECREASE:
    case EVENT_TYPE_PRICE_INCREASE:
    case EVENT_TYPE_PRICE_DECREASE:
    case EVENT_TYPE_WAGE_INCREASE:
    case EVENT_TYPE_WAGE_DECREASE:
        return amount == 0 && !amount_rolls();
    default:
        return false;
    }
}

void mission_scenario_event_t::negate() {
    amount = -amount;
    if (amount_rolls()) {
        amount_range = {1 - amount_range.y, 1 - amount_range.x};
    }
}

event_ph_value mission_scenario_event_t::item() const {
    const int16_t first = event == EVENT_TYPE_INVASION ? (int16_t)invader : (int16_t)resource;
    const auto other
      = [&](size_t index) { return index < or_resources.size() ? (int16_t)or_resources[index] : (int16_t)-1; };
    return {first, first, other(0), other(1)};
}

event_ph_t mission_scenario_event_t::build() const {
    event_ph_t e = {};
    e.type = event;
    if (event == EVENT_TYPE_NONE) {
        return e;
    }
    const auto value = [](int fixed, vec2i range) {
        const bool rolled = range.x >= 0 && range.y >= 0;
        return event_ph_value{(int16_t)fixed, (int16_t)(rolled ? -1 : fixed), (int16_t)range.x, (int16_t)range.y};
    };
    const bool invasion = event == EVENT_TYPE_INVASION;
    const event_ph_value from = invasion ? value(point, point_range) : event_ph_value{-1, -1, -1, -1};
    e.tag_id = tag;
    e.event_trigger_type = trigger();
    e.time = date();
    e.item = item();
    e.amount = value(amount, amount_range);
    e.months_initial = months;
    e.location_fields = {from.value, from.f_fixed, from.f_min, from.f_max};
    e.invasion_attack_target = invasion ? (int8_t)target : 0;
    e.phrase_var = invasion ? (int8_t)warships : 0;
    e.subtype = subtype;
    e.city_id = -1;
    e.sender_faction = sender == EVENT_SENDER_PHARAOH;
    e.on_completed_action = ok;
    e.on_refusal_action = refused;
    e.on_too_late_action = late;
    e.on_defeat_action = defeat;
    e.outcome_reasons = {ok_reason, refused_reason, late_reason, defeat_reason};
    return e;
}

void mission_event_t::create(int with_tag, bool linked) const {
    event_manager_t& events = scenario().events;
    const e_event_trigger_type trigger = !linked     ? EVENT_TRIGGER_ONCE
                                         : recurring ? EVENT_TRIGGER_RECURRING
                                                     : EVENT_TRIGGER_ONLY_VIA_EVENT;
    const int8_t city_id = city.empty() ? -1 : (int8_t)empire().find_city_name_id(city.c_str());
    event_ph_t* created = nullptr;
    if (event == EVENT_TYPE_REQUEST) {
        created
          = events.create_good_request(with_tag, resource, amount, std::max(months, 0), subtype, trigger, city_id);
    } else {
        created = events.create_chain_event(with_tag, event, amount, resource, subtype, city_id, trigger);
        if (months != not_set) {
            events.set_request_param(with_tag, "months_initial", months);
        }
    }
    if (sender != EVENT_SENDER_USUAL) {
        events.set_request_sender_faction(with_tag, sender == EVENT_SENDER_PHARAOH);
    }
    if (!created) {
        return;
    }
    created->outcome_reasons = {ok_reason, refused_reason, late_reason, defeat_reason};
    if (trigger == EVENT_TRIGGER_ONCE) {
        event_reasons().explain(*created);
    }
}

void mission_event_t::link(int with_tag) const {
    event_manager_t& events = scenario().events;
    if (ok) {
        events.set_request_completed_action(with_tag, ok);
    }
    if (refused) {
        events.set_request_refusal_action(with_tag, refused);
    }
    if (late) {
        events.set_request_too_late_action(with_tag, late);
    }
    if (defeat) {
        events.set_request_defeat_action(with_tag, defeat);
    }
}

void mission_event_t::mark_done(int year_since_start) const {
    if (done.empty()) {
        return;
    }
    if (every_year) {
        scenario().vars.set_int(done, year_since_start);
    } else {
        scenario().vars.set_bool(done, true);
    }
}

bool mission_event_t::gate_open(int now) const {
    return gate.empty() || mission_gate_t{gate, resource, subtype}.is_open(now);
}

bool mission_event_t::is_due(int year_since_start, int month_now) const {
    const int now = year_since_start * 12 + month_now;
    const int date = year * 12 + month;
    if (every_year) {
        const bool in_time = or_later ? now >= date : (year_since_start >= year && month_now == month);
        return in_time && scenario().vars.get_int(done) != year_since_start && gate_open(now);
    }
    return !scenario().vars.get_bool(done) && (or_later ? now >= date : now == date) && gate_open(now);
}

xstring mission_gate_t::was_busy(const xstring& name) {
    return bstring128(name.c_str(), "_was_busy").c_str();
}

xstring mission_gate_t::idle_since(const xstring& name) {
    return bstring128(name.c_str(), "_idle_since_abs").c_str();
}

void mission_gate_t::register_vars(const xstring& name, settings_vars_t& vars) {
    vars.set_bool(was_busy(name), false);
    vars.set_float(idle_since(name), -1.f);
}

bool mission_gate_t::request_active() const {
    for (int i = 0; i < scenario().events.events_count(); ++i) {
        const event_ph_t* e = scenario().events.at(i);
        if (!e || e->type != EVENT_TYPE_REQUEST || !e->is_active || e->item.value != resource) {
            continue;
        }
        if (resource != RESOURCE_TROOPS || e->subtype == subtype) {
            return true;
        }
    }
    return false;
}

void mission_gate_t::update(int now) const {
    settings_vars_t& vars = scenario().vars;
    if (request_active()) {
        vars.set_bool(was_busy(name), true);
    } else if (vars.get_bool(was_busy(name))) {
        vars.set_bool(was_busy(name), false);
        vars.set_int(idle_since(name), now);
    }
}

bool mission_gate_t::is_open(int now) const {
    update(now);
    const int idle = scenario().vars.get_int(idle_since(name), -1);
    return !request_active() && (idle < 0 || now > idle);
}

int mission_raid_t::roll_point() const {
    const bool rolled = point_range.x >= 0 && point_range.y >= 0;
    int16_t field[4] = {(int16_t)point, (int16_t)(rolled ? -1 : point), (int16_t)point_range.x, (int16_t)point_range.y};
    int32_t seed = 1;
    randomize_event_fields(field, &seed);
    return field[0];
}

e_enemy_type mission_raid_t::army() const {
    if (enemy != ENEMY_COUNT) {
        return enemy;
    }
    switch (invader) {
    case EVENT_INVADER_EGYPT:
    case EVENT_INVADER_PHARAOH:
        return ENEMY_12_EGYPTIAN;
    case EVENT_INVADER_BEDUINS:
        return ENEMY_13_BEDOUIN;
    default:
        return scenario().enemy_id;
    }
}

event_ph_t mission_raid_t::event(const mission_raid_state_t& state) const {
    event_ph_t e = {};
    e.type = EVENT_TYPE_INVASION;
    e.event_id = id;
    const event_ph_t* cause = state.cause ? event_manager_t::find_event_by_tag(state.cause) : nullptr;
    e.parent_id = cause ? cause->event_id : -1;
    e.parent_phrase = (uint16_t)state.reason;
    e.outcome_reasons[EVENT_ACTION_COMPLETED] = ok_reason;
    e.item.value = invader;
    e.amount.value = size;
    e.months_initial = months;
    e.city_id = -1;
    e.location_fields = {(int16_t)state.point, -1, -1, -1};
    return e;
}

int mission_raid_t::warn(const mission_raid_state_t& state, int months_since) const {
    return scenario_invasion_post_warning(event(state), months_since);
}

int mission_raid_t::attack(const mission_raid_state_t& state, tile2i land_tile) const {
    static constexpr int first_sea_point = 9;
    const int from_point = state.point;
    invasion_opts_t opts;
    opts.enemy_type = army();
    opts.size = size;
    opts.invasion_id = id;
    opts.attack_type = formation_attack_from_event_target(target);
    opts.announce = false;
    opts.invasion_point = tile2i(-1, -1);
    if (from_point >= first_sea_point) {
        opts.via_sea = true;
        opts.sea_point_index = (int8_t)(from_point - first_sea_point);
        opts.warships = warships;
    } else if (opts.enemy_type != ENEMY_11_PERSIAN) {
        opts.invasion_point = land_tile;
    }
    const int seq = invasions().start(opts);
    if (seq) {
        scenario_invasion_post_attack_alert(event(state), seq);
    }
    logs::info("akhenaten: mission raid %s id=%d enemy=%d size=%d location=%d warships=%d seq=%d", key.c_str(), id,
      opts.enemy_type, size, from_point, opts.warships, seq);
    return seq;
}

mission_scenario_event_t* mission_timeline_t::event_row(int index) {
    if (index < 0 || index >= MAX_EVENTS) {
        logs::error("[mission] event row %d is out of 0-%d", index, MAX_EVENTS - 1);
        return nullptr;
    }
    if (index >= (int)scenario_events.size()) {
        scenario_events.resize(index + 1);
    }
    mission_scenario_event_t& row = scenario_events[index];
    if (row.event != EVENT_TYPE_NONE) {
        logs::error("[mission] event row %d is given twice", index);
        return nullptr;
    }
    return &row;
}

bool mission_timeline_t::runs_invasions() const {
    return raids.empty() && std::any_of(scenario_events.begin(), scenario_events.end(), [](const auto& row) {
        return row.event == EVENT_TYPE_INVASION && !row.by_favour;
    });
}

void mission_timeline_t::register_vars(settings_vars_t& vars) const {
    static constexpr float never = -1.f;
    if (!start_message.empty()) {
        vars.set_bool("start_message_shown", false);
    }
    if (!raids.empty()) {
        vars.set_string("raids", "");
    }
    for (const mission_chained_group_t& group : chained_groups) {
        vars.set_bool(group.done, false);
    }
    for (const mission_event_t& row : calendar) {
        if (!row.done.empty() && row.every_year) {
            vars.set_float(row.done, never);
        } else if (!row.done.empty()) {
            vars.set_bool(row.done, false);
        }
        if (!row.gate.empty()) {
            mission_gate_t::register_vars(row.gate, vars);
        }
    }
    for (const mission_gate_t& gate : gates) {
        mission_gate_t::register_vars(gate.name, vars);
    }
}

void mission_timeline_t::apply_settings() const {
    scenario_data_t& mission = scenario();
    if (start_year) {
        mission.start_year = start_year;
    }
    if (climate != climate_of_map) {
        mission.climate = climate;
    }
    int* const slots[] = {&mission.monuments.first, &mission.monuments.second, &mission.monuments.third};
    for (size_t i = 0; i < monuments.size(); i++) {
        *slots[i] = monuments[i];
    }
    mission.alt_predator_type |= alt_predator_type;
}

void mission_timeline_t::show_start_message() const {
    static constexpr pcstr shown = "start_message_shown";
    if (start_message.empty()) {
        return;
    }
    settings_vars_t& vars = scenario().vars;
    const bool early_save = game_session().last_loaded == e_session_save && simtime().year == scenario().start_year
                            && simtime().month == MONTH_JANUARY;
    if (vars.get_bool(shown) && early_save) {
        vars.set_bool(shown, false);
        logs::info("mission_start_message: cleared for early save load m=%d", simtime().month);
    }
    if (!vars.get_bool(shown)) {
        messages::popup(start_message, 0, 0);
        vars.set_bool(shown, true);
    }
}

int mission_timeline_t::group_end(int group) const {
    return group + 1 < (int)chained_groups.size() ? chained_groups[group + 1].first : (int)chained.size();
}

int mission_timeline_t::raid_index(const xstring& key) const {
    for (int i = 0; i < (int)raids.size(); i++) {
        if (raids[i].key == key) {
            return i;
        }
    }
    logs::error("[mission] no raid %s", key.empty() ? "" : key.c_str());
    return -1;
}

tile2i mission_timeline_t::land_tile(int from_point) const {
    for (int i = 0; i < MAX_INVASION_POINTS_LAND; i++) {
        const int index = (from_point - 1 + i) % MAX_INVASION_POINTS_LAND;
        if (index >= 0 && index < (int)land_points.size()) {
            return tile2i(land_points[index].x, land_points[index].y);
        }
    }
    return scenario().map.exit_point;
}

int mission_timeline_t::attack(const mission_raid_t& raid, const mission_raid_state_t& state) const {
    return raid.attack(state, land_tile(state.point));
}

bool mission_timeline_t::has_event(int tag) const {
    const auto same = [tag](const auto& row) { return row.tag == tag; };
    return tag == 0 || std::any_of(chained.begin(), chained.end(), same)
           || std::any_of(calendar.begin(), calendar.end(), same)
           || std::any_of(scenario_events.begin(), scenario_events.end(), same);
}

bool mission_timeline_t::links_valid() const {
    bool valid = true;
    const auto check = [&](int from, int to) {
        if (!has_event(to)) {
            logs::error("[mission] event %d leads to %d, which is not in the timeline", from, to);
            valid = false;
        }
    };
    for (const auto* rows : {&chained, &calendar}) {
        for (const mission_event_t& row : *rows) {
            for (const int to : {row.ok, row.refused, row.late, row.defeat, row.fires}) {
                check(row.tag, to);
            }
        }
    }
    for (const mission_raid_t& raid : raids) {
        check(raid.id, raid.fires);
        valid &= raid.next.empty() || raid_index(raid.next) >= 0;
    }
    return valid;
}

mission_raid_state_t* mission_raid_states_t::find(const xstring& key) {
    for (mission_raid_state_t& row : rows) {
        if (row.key == key) {
            return &row;
        }
    }
    return nullptr;
}

void mission_raid_states_t::arm(const mission_raid_t& raid, int date) {
    mission_raid_state_t* state = find(raid.key);
    if (!state) {
        state = &rows.emplace_back();
    }
    *state = {raid.key, date, raid.roll_point(), 0, false};
    event_ph_t event = raid.event(*state);
    event_reasons().explain(event);
    state->reason = event.parent_phrase;
    state->cause = event.parent_phrase ? event_reasons().cause_tag() : 0;
    logs::info("akhenaten: mission raid %s due m%d location %d", raid.key.c_str(), date, state->point);
}

void mission_raid_states_t::read(const xstring& text) {
    rows.clear();
    pcstr at = text.empty() ? "" : text.c_str();
    while ((at = strchr(at, '"')) != nullptr && !rows.full()) {
        char key[64] = "";
        char done[8] = "";
        int used = 0;
        mission_raid_state_t row;
        const int fields = sscanf(at, "\"%63[^\"]\":{\"date\":%d,\"loc\":%d,\"seq\":%d,\"done\":%7[a-z]%n", key,
          &row.date, &row.point, &row.seq, done, &used);
        if (fields != 5 || !used) {
            logs::error("[mission] unknown raid state: %s", at);
            return;
        }
        sscanf(at + used, ",\"reason\":%d,\"cause\":%d", &row.reason, &row.cause);
        row.key = key;
        row.done = !strcmp(done, "true");
        rows.push_back(row);
        at = strchr(at + used, '}');
        if (!at) {
            return;
        }
    }
}

xstring mission_raid_states_t::text() const {
    std::string result = "{";
    for (const mission_raid_state_t& row : rows) {
        bstring256 item;
        item.printf("%s\"%s\":{\"date\":%d,\"loc\":%d,\"seq\":%d,\"done\":%s,\"reason\":%d,\"cause\":%d}",
          result.size() > 1 ? "," : "", row.key.c_str(), row.date, row.point, row.seq, row.done ? "true" : "false",
          row.reason, row.cause);
        result += item.c_str();
    }
    result += "}";
    return xstring(result.c_str());
}
