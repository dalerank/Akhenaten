#pragma once

#include "core/archive.h"
#include "core/image_groups.h"
#include "core/settings_vars.h"
#include "core/svector.h"
#include "core/vec2i.h"
#include "core/xstring.h"
#include "figure/figure_type.h"
#include "game/resource.h"
#include "game/simulation_time.h"
#include "scenario/scenario.h"
#include "scenario/scenario_event_manager.h"

enum e_goal_monument : uint8_t {
    GOAL_MONUMENT_NONE = 0,
    GOAL_MONUMENT_SMALL_BENT_PYRAMID = 1,
    GOAL_MONUMENT_MEDIUM_BENT_PYRAMID = 2,
    GOAL_MONUMENT_SMALL_MUDBRICK_PYRAMID = 3,
    GOAL_MONUMENT_MEDIUM_MUDBRICK_PYRAMID = 4,
    GOAL_MONUMENT_LARGE_MUDBRICK_PYRAMID = 5,
    GOAL_MONUMENT_MUDBRICK_PYRAMID_COMPLEX = 6,
    GOAL_MONUMENT_GRAND_MUDBRICK_PYRAMID_COMPLEX = 7,
    GOAL_MONUMENT_SMALL_STEPPED_PYRAMID = 8,
    GOAL_MONUMENT_MEDIUM_STEPPED_PYRAMID = 9,
    GOAL_MONUMENT_LARGE_STEPPED_PYRAMID = 10,
    GOAL_MONUMENT_STEPPED_PYRAMID_COMPLEX = 11,
    GOAL_MONUMENT_GRAND_STEPPED_PYRAMID_COMPLEX = 12,
    GOAL_MONUMENT_SMALL_PYRAMID = 13,
    GOAL_MONUMENT_MEDIUM_PYRAMID = 14,
    GOAL_MONUMENT_LARGE_PYRAMID = 15,
    GOAL_MONUMENT_PYRAMID_COMPLEX = 16,
    GOAL_MONUMENT_GRAND_PYRAMID_COMPLEX = 17,
    GOAL_MONUMENT_SMALL_MASTABA = 18,
    GOAL_MONUMENT_MEDIUM_MASTABA = 19,
    GOAL_MONUMENT_LARGE_MASTABA = 20,
    GOAL_MONUMENT_SPHINX = 21,
    GOAL_MONUMENT_SMALL_OBELISK = 22,
    GOAL_MONUMENT_LARGE_OBELISK = 23,
    GOAL_MONUMENT_SUN_TEMPLE = 24,
    GOAL_MONUMENT_MAUSOLEUM_A = 25,
    GOAL_MONUMENT_MAUSOLEUM_B = 26,
    GOAL_MONUMENT_MAUSOLEUM_C = 27,
    GOAL_MONUMENT_PHAROS_LIGHTHOUSE = 28,
    GOAL_MONUMENT_ALEXANDRIA_LIBRARY = 29,
    GOAL_MONUMENT_CAESAREUM = 30,
    GOAL_MONUMENT_COLOSSI = 31,
    GOAL_MONUMENT_TEMPLE_OF_LUXOR = 32,
    GOAL_MONUMENT_SMALL_ROYAL_TOMB = 33,
    GOAL_MONUMENT_MEDIUM_ROYAL_TOMB = 34,
    GOAL_MONUMENT_LARGE_ROYAL_TOMB = 35,
    GOAL_MONUMENT_GRAND_ROYAL_TOMB = 36,
    GOAL_MONUMENT_ABU_SIMBEL = 37,
};

enum e_event_sender : uint8_t {
    EVENT_SENDER_USUAL,
    EVENT_SENDER_CITY,
    EVENT_SENDER_PHARAOH,
};

enum e_empire_access : uint8_t {
    EMPIRE_ACCESS_UNCHANGED,
    EMPIRE_ACCESS_CLOSED,
    EMPIRE_ACCESS_OPEN,
};

struct mission_scenario_event_t {
    static constexpr int no_action = -1;
    static constexpr int not_set = -1;

    int tag = 0;
    e_event_type event = EVENT_TYPE_NONE;
    int year = not_set;
    vec2i year_range = {-1, -1};
    e_month month = MONTH_JANUARY;
    bool recurring = false;
    int delay = 0;
    vec2i delay_range = {-1, -1};
    bool by_favour = false;
    bool spent = false;
    e_resource resource = RESOURCE_NONE;
    svector<e_resource, 2> or_resources;
    e_event_invader invader = EVENT_INVADER_ENEMY;
    int amount = 0;
    vec2i amount_range = {-1, -1};
    int months = 0;
    int point = 0;
    vec2i point_range = {-1, -1};
    e_event_attack target = EVENT_ATTACK_TARGET_RANDOM;
    int warships = 0;
    e_event_subtype subtype = EVENT_SUBTYPE_MSG_CITY_SAVED;
    xstring city;
    svector<xstring, 12> cities;
    e_event_sender sender = EVENT_SENDER_USUAL;
    int ok = no_action;
    e_event_reason ok_reason = EVENT_REASON_AUTOMATIC;
    int refused = no_action;
    e_event_reason refused_reason = EVENT_REASON_AUTOMATIC;
    int late = no_action;
    e_event_reason late_reason = EVENT_REASON_AUTOMATIC;
    int defeat = no_action;
    e_event_reason defeat_reason = EVENT_REASON_AUTOMATIC;

    bool dated() const { return year != not_set || year_range.x >= 0; }
    bool amount_rolls() const { return amount_range.x < amount_range.y; }
    bool lacks_amount() const;
    bool falls() const { return amount_rolls() ? amount_range.x < 0 : amount < 0; }
    void negate();
    e_event_trigger_type trigger() const;
    event_ph_date date() const;
    event_ph_value item() const;
    event_ph_t build() const;
};
ANK_CONFIG_REFLECT(mission_scenario_event_t, tag, event, year, year_range, month, recurring, delay, delay_range,
  by_favour, spent, resource, or_resources, invader, amount, amount_range, months, point, point_range, target, warships,
  subtype, city, cities, sender, ok, ok_reason, refused, refused_reason, late, late_reason, defeat, defeat_reason)

struct mission_event_t {
    static constexpr int not_set = -1;

    int tag = 0;
    e_event_type event = EVENT_TYPE_NONE;
    int year = not_set;
    e_month month = MONTH_JANUARY;
    bool every_year = false;
    bool or_later = false;
    bool recurring = false;
    e_resource resource = RESOURCE_NONE;
    int amount = 0;
    int months = not_set;
    e_event_subtype subtype = EVENT_SUBTYPE_MSG_CITY_SAVED;
    xstring city;
    e_event_sender sender = EVENT_SENDER_USUAL;
    int ok = 0;
    e_event_reason ok_reason = EVENT_REASON_AUTOMATIC;
    int refused = 0;
    e_event_reason refused_reason = EVENT_REASON_AUTOMATIC;
    int late = 0;
    e_event_reason late_reason = EVENT_REASON_AUTOMATIC;
    int defeat = 0;
    e_event_reason defeat_reason = EVENT_REASON_AUTOMATIC;
    int fires = 0;
    bool queued = false;
    xstring gate;
    xstring done;

    bool falls() const { return amount < 0; }
    void negate() { amount = -amount; }
    bool is_due(int year_since_start, int month_now) const;
    void mark_done(int year_since_start) const;
    void create(int with_tag, bool linked) const;
    void link(int with_tag) const;

private:
    bool gate_open(int now) const;
};
ANK_CONFIG_REFLECT(mission_event_t, tag, event, year, month, every_year, or_later, recurring, resource, amount, months,
  subtype, city, sender, ok, ok_reason, refused, refused_reason, late, late_reason, defeat, defeat_reason, fires,
  queued, gate, done)

struct mission_chained_group_t {
    xstring done;
    int first = 0;
};
ANK_CONFIG_REFLECT(mission_chained_group_t, done, first)

struct mission_gate_t {
    xstring name;
    e_resource resource = RESOURCE_NONE;
    e_event_subtype subtype = EVENT_SUBTYPE_CITY_ASKS_FOR_TROOPS;

    void update(int now) const;
    bool is_open(int now) const;
    static void register_vars(const xstring& name, settings_vars_t& vars);

private:
    static xstring was_busy(const xstring& name);
    static xstring idle_since(const xstring& name);
    bool request_active() const;
};
ANK_CONFIG_REFLECT(mission_gate_t, name, resource, subtype)

struct mission_raid_state_t {
    xstring key;
    int date = 0;
    int point = 0;
    int seq = 0;
    bool done = false;
    int reason = 0;
    int cause = 0;
};
ANK_CONFIG_REFLECT(mission_raid_state_t, key, date, point, seq, done, reason, cause)

struct mission_raid_t {
    xstring key;
    int id = 0;
    int year = mission_event_t::not_set;
    e_month month = MONTH_JANUARY;
    e_event_invader invader = EVENT_INVADER_ENEMY;
    e_enemy_type enemy = ENEMY_COUNT;
    int size = 0;
    int months = 0;
    int point = 0;
    vec2i point_range = {-1, -1};
    e_event_attack target = EVENT_ATTACK_TARGET_RANDOM;
    int warships = 0;
    bool recurring = false;
    int fires = 0;
    xstring next;
    int next_delay = 0;
    e_event_reason ok_reason = EVENT_REASON_AUTOMATIC;

    bool starts_at(int now) const { return year != mission_event_t::not_set && now == year * 12 + month; }
    int roll_point() const;
    event_ph_t event(const mission_raid_state_t& state) const;
    int warn(const mission_raid_state_t& state, int months_since) const;
    int attack(const mission_raid_state_t& state, tile2i land_tile) const;

private:
    e_enemy_type army() const;
};
ANK_CONFIG_REFLECT(mission_raid_t, key, id, year, month, invader, enemy, size, months, point, point_range, target,
  warships, recurring, fires, next, next_delay, ok_reason)

struct mission_timeline_t {
    using scenario_rows = svector<mission_scenario_event_t, MAX_EVENTS>;
    using event_rows = svector<mission_event_t, 64>;
    using raid_rows = svector<mission_raid_t, 48>;
    using gate_rows = svector<mission_gate_t, 8>;

    static constexpr e_climate climate_of_map = (e_climate)-1;
    static constexpr int no_empire_map = -1;

    xstring start_message;
    svector<e_pack, 16> image_packs;
    int start_year = 0;
    e_climate climate = climate_of_map;
    svector<e_goal_monument, 3> monuments;
    bool alt_predator_type = false;
    int empire_map = no_empire_map;
    e_empire_access empire_access = EMPIRE_ACCESS_UNCHANGED;
    e_enemy_type enemy = ENEMY_COUNT;

    bool empty_event_list = false;
    scenario_rows scenario_events;
    event_rows chained;
    svector<mission_chained_group_t, 16> chained_groups;
    event_rows calendar;
    gate_rows gates;
    raid_rows raids;
    svector<vec2i, MAX_INVASION_POINTS_LAND> land_points;

    mission_scenario_event_t* event_row(int index);
    bool runs_invasions() const;
    void register_vars(settings_vars_t& vars) const;
    void apply_settings() const;
    void show_start_message() const;
    int raid_index(const xstring& key) const;
    int attack(const mission_raid_t& raid, const mission_raid_state_t& state) const;
    bool links_valid() const;
    int first_grouped() const { return chained_groups.empty() ? (int)chained.size() : chained_groups.front().first; }
    int group_end(int group) const;

private:
    bool has_event(int tag) const;
    tile2i land_tile(int from_point) const;
};
ANK_CONFIG_REFLECT(mission_timeline_t, start_message, image_packs, start_year, climate, monuments, alt_predator_type,
  empire_map, empire_access, enemy, empty_event_list, scenario_events, chained, chained_groups, calendar, gates, raids)

struct mission_raid_states_t {
    svector<mission_raid_state_t, 48> rows;

    mission_raid_state_t* find(const xstring& key);
    void arm(const mission_raid_t& raid, int date);
    void read(const xstring& text);
    xstring text() const;
};
ANK_CONFIG_REFLECT(mission_raid_states_t, rows)
