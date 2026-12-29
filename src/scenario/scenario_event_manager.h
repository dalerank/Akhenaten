#pragma once

#include "core/archive.h"
#include "core/xstring.h"
#include "core/tokenum.h"
#include "core/variant.h"
#include "core/svector.h"
#include "game/simulation_time.h"
#include "game/resource.h"

#include <vector>

enum e_event_type : uint8_t {
    EVENT_TYPE_NONE = 0,

    EVENT_TYPE_REQUEST = 1,
    EVENT_TYPE_INVASION = 2,
    EVENT_TYPE_EARTHQUAKE = 3,

    EVENT_TYPE_SEA_TRADE_PROBLEM = 6,
    EVENT_TYPE_LAND_TRADE_PROBLEM = 7,
    EVENT_TYPE_WAGE_INCREASE = 8,
    EVENT_TYPE_WAGE_DECREASE = 9,
    EVENT_TYPE_CONTAMINATED_WATER = 10,
    EVENT_TYPE_GOLD_MINE_COLLAPSE = 11,
    EVENT_TYPE_CLAY_PIT_FLOOD = 12,
    EVENT_TYPE_DEMAND_INCREASE = 13,
    EVENT_TYPE_DEMAND_DECREASE = 14,
    EVENT_TYPE_PRICE_INCREASE = 15,
    EVENT_TYPE_PRICE_DECREASE = 16,
    EVENT_TYPE_REPUTATION_INCREASE = 17,
    EVENT_TYPE_REPUTATION_DECREASE = 18,
    EVENT_TYPE_CITY_STATUS_CHANGE = 19,
    EVENT_TYPE_MESSAGE = 20,
    EVENT_TYPE_FAILED_FLOOD = 21,
    EVENT_TYPE_PERFECT_FLOOD = 22,
    EVENT_TYPE_GIFT_FROM_PHARAOH = 23,
    EVENT_TYPE_LOCUSTS = 24,
    EVENT_TYPE_FROGS = 25,
    EVENT_TYPE_HAILSTORM = 26,
    EVENT_TYPE_BLOOD_RIVER = 27,
    EVENT_TYPE_CRIME_WAVE = 28,

    EVENT_TYPE_MUMMY = 29,
    EVENT_TYPE_FOREIGN_ARMY_ATTACK_WARNING = 30,
    EVENT_TYPE_DISTANT_BATTLE = 31,
    EVENT_TYPE_DISTANT_BATTLE_WON = 32,

    EVENT_TYPE_MAX,
};
using e_event_type_tokens_t = token_holder<e_event_type, EVENT_TYPE_NONE, EVENT_TYPE_MAX>;
extern const e_event_type_tokens_t e_event_type_tokens;

enum e_event_state : uint8_t {
    e_event_state_initial = 0,
    e_event_state_in_progress = 1,
    e_event_state_overdue = 2,
    e_event_state_finished = 3,
    e_event_state_finished_late = 4,
    e_event_state_failed = 5,
    e_event_state_received = 6,
    e_event_state_already_fired = 7,
    // Requests after the dispatch (OG REQUEST_STATE_DISPATCHED / _DISPATCHED_LATE): on the way.
    e_event_state_dispatched = 8,
    e_event_state_dispatched_late = 9,
    // Troop requests (OG REQUEST_STATE_RECEIVED / TROOPS_RETURN / TROOPS_RETURN_TOO_LATE).
    e_event_state_troops_away = 10,
    e_event_state_troops_return = 11,
    e_event_state_troops_return_too_late = 12,
    e_event_state_max
};
using e_event_state_tokens_t = token_holder<e_event_state, e_event_state_initial, e_event_state_max>;
extern const e_event_state_tokens_t e_event_state_tokens;

// Aliases share numeric ids across REQUEST / MESSAGE / CITY_STATUS. token_holder
// exposes the *first* name at each value to JS; other aliases are registered
// separately in scenario_event_manager.cpp.
enum e_event_subtype : uint8_t {
    EVENT_SUBTYPE_MSG_CITY_SAVED = 0,         // MESSAGE (JS primary for 0)
    EVENT_SUBTYPE_CITY_FELL_TO_ENEMY = 0,     // CITY_STATUS
    EVENT_SUBTYPE_GENERIC_REQUEST = 0,        // REQUEST
    EVENT_SUBTYPE_MSG_BATTLE_WON = 1,         // MESSAGE (JS primary for 1)
    EVENT_SUBTYPE_FOREIGN_CITY_CONQUERED = 1, // CITY_STATUS
    EVENT_SUBTYPE_CITY_ASKS_FOR_TROOPS = 1,
    EVENT_SUBTYPE_MSG_DISTANT_BATTLE_LOST = 2,
    EVENT_SUBTYPE_DISTANT_BATTLE = 2,
    EVENT_SUBTYPE_NEW_TRADE_ROUTE = 2,
    EVENT_SUBTYPE_MSG_ACKNOWLEDGEMENT = 3,
    EVENT_SUBTYPE_REQ_FOR_FESTIVAL = 3,
    EVENT_SUBTYPE_LOST_TRADE_ROUTE = 3,
    EVENT_SUBTYPE_CITY_UNDER_SIEGE = 4,
    EVENT_SUBTYPE_CONSTRUCTION_PROJECT = 4,
    EVENT_SUBTYPE_FAMINE = 5,
    EVENT_SUBTYPE_CITY_GENERIC_TROUBLE = 6,
    EVENT_SUBTYPE_MAX
};
using e_event_subtype_tokens_t = token_holder<e_event_subtype, EVENT_SUBTYPE_MSG_CITY_SAVED, EVENT_SUBTYPE_MAX>;
extern const e_event_subtype_tokens_t e_event_subtype_tokens;

enum e_event_faction_request {
    EVENT_FACTION_REQUEST_FROM_CITY = 0,
    EVENT_FACTION_REQUEST_FROM_PHARAOH = 1,
};

enum e_event_trigger_type {
    EVENT_TRIGGER_ONCE = 0,
    EVENT_TRIGGER_ONLY_VIA_EVENT = 1,   // chain child — fired only via parent on_*_action
    EVENT_TRIGGER_RECURRING = 2,
    EVENT_TRIGGER_ALREADY_FIRED = 4,    // 0x04 — one-time completed
    EVENT_TRIGGER_ACTIVATED_8 = 8,      // 0x08 — "automatic" / active chain clone
    EVENT_TRIGGER_BY_RATING = 10,       // unused/legacy name; original editor uses 0x10 for favour
    EVENT_TRIGGER_ACTIVATED_12 = 12,    // 0x0C — automatic completed
    // Pharaoh editor "triggered by favor" (Heaven forums: occur byte 0x10).
    // Invasion with this trigger fires when Kingdom Rating collapses — not on calendar.
    EVENT_TRIGGER_BY_FAVOUR = 16,       // 0x10
    EVENT_TRIGGER_BY_FAVOUR_IN_USE = 20,// 0x14 — favour invasion in progress / spent

    EVENT_TRIGGER_MAX
};
using e_event_trigger_type_tokens_t = token_holder<e_event_trigger_type, EVENT_TRIGGER_ONCE, EVENT_TRIGGER_MAX>;
extern const e_event_trigger_type_tokens_t e_event_trigger_type_tokens;

enum e_event_invader : uint8_t {
    EVENT_INVADER_ENEMY = 1,
    EVENT_INVADER_EGYPT = 2,
    EVENT_INVADER_PHARAOH = 3,
    EVENT_INVADER_BEDUINS = 4,
    EVENT_INVADER_MAX
};
using e_event_invader_tokens_t = token_holder<e_event_invader, EVENT_INVADER_ENEMY, EVENT_INVADER_MAX>;
extern const e_event_invader_tokens_t e_event_invader_tokens;

enum e_event_attack : uint8_t {
    EVENT_ATTACK_TARGET_FOOD = 0,
    EVENT_ATTACK_TARGET_VAULTS = 1,
    EVENT_ATTACK_TARGET_BEST_BUILDINGS = 2,
    EVENT_ATTACK_TARGET_TROOPS = 3,
    EVENT_ATTACK_TARGET_RANDOM = 4,
    EVENT_ATTACK_TARGET_MAX
};
using e_event_attack_tokens_t = token_holder<e_event_attack, EVENT_ATTACK_TARGET_FOOD, EVENT_ATTACK_TARGET_MAX>;
extern const e_event_attack_tokens_t e_event_attack_tokens;

enum e_event_reason : uint8_t {
    EVENT_REASON_AUTOMATIC = 0,
    EVENT_REASON_DIRECT_RESULT = 1, // because
    EVENT_REASON_INCIDENTALLY = 2,  // (no conjunction)
    EVENT_REASON_IN_SPITE_OF = 3,   // even though...
    EVENT_REASON_NO_CAUSE = 4,
    EVENT_REASON_CYCLICAL = 5,
    EVENT_REASON_SPECIFIC = 6,
};

// OG scenario_internal.h gift_state, kept in event_state of EVENT_TYPE_GIFT_FROM_PHARAOH.
enum e_gift_state : uint8_t {
    GIFT_STATE_NEW = 0,
    GIFT_STATE_OFFERED = 1,
    GIFT_STATE_OFFER_AGAIN = 2,
    GIFT_STATE_OFFERED_AGAIN = 3,
    GIFT_STATE_OFFER_LAST = 4,
    GIFT_STATE_OFFERED_LAST = 5,
    GIFT_STATE_ACCEPTED = 6,
    GIFT_STATE_REFUSED = 7,
    GIFT_STATE_TOO_LATE = 8,
    GIFT_STATE_DONE = 9,
};

// OG gift_button_flag: the replies a gift message offers.
enum e_gift_button : uint8_t {
    GIFT_BUTTON_REFUSE = 1,
    GIFT_BUTTON_LATER = 2,
    GIFT_BUTTON_ACCEPT = 4,
};

enum e_event_action : int8_t {
    EVENT_ACTION_NONE = -1,
    EVENT_ACTION_COMPLETED = 0,
    EVENT_ACTION_REFUSED = 1,
    EVENT_ACTION_TOOLATE = 2,
    EVENT_ACTION_DEFEAT = 3,
    EVENT_ACTION_MAX = 4,
};

struct event_ph_value {
    int16_t value;
    int16_t f_fixed;
    int16_t f_min;
    int16_t f_max;

    void archive_load(archive arch);
};
ANK_CONFIG_STRUCT(event_ph_value, value)

struct event_ph_date {
    int16_t year;
    int16_t month;
    int16_t year_min;
    int16_t year_max;

    int roll_year() const;
};
ANK_CONFIG_STRUCT(event_ph_date, year, month)

struct event_ph_t {
    int16_t num_total_header;
    int16_t parent_amount;
    int16_t event_id;
    e_event_type type;
    event_ph_value item;
    event_ph_value amount;
    event_ph_date time;
    std::array<int16_t, 4> location_fields;
    int16_t on_completed_action;
    int16_t on_refusal_action;
    e_event_trigger_type event_trigger_type;
    uint16_t tag_id;
    uint8_t months_initial;
    uint8_t quest_months_left;
    e_event_state event_state;
    bool is_overdue;
    bool is_active;
    bool can_comply_dialog_shown;
    bool appear_dialgow_shown;
    int16_t parent_id;
    int8_t phrase_var; // OG phrase_var: the warships of a sea invasion (mission key `warships`)
    int8_t parent_item;
    int8_t invasion_attack_target;
    // OG scenario_event.data: 22 bytes, read by type.
    union {
        struct {
            int16_t duration;
            int16_t delay;
            int16_t ticks;
            std::array<int16_t, 8> locations; // 4 fronts, x/y
        } earthquake;
        struct {
            int16_t countdown;
            int16_t total;
        } sweep; // blood river: OG map_sweep_countdown / map_sweep_total
        struct {
            int32_t kingdom;       // editor request slot
            uint8_t months_margin; // troop request: OG months_margin (its slot 0x61 holds city_id here)
        } request;
    } data;
    int16_t earthquake_step;
    int16_t on_too_late_action;
    int16_t on_defeat_action;
    int8_t sender_faction;
    uint8_t invasion_warnings_shown; // bit w = OG invasion_warnings[w] already posted
    std::array<int16_t, 4> route_fields;
    int8_t subtype;
    int8_t city_id;
    uint8_t coin; // troop request: which month the last reminder comes
    uint8_t parent_city;
    image_desc image;
    std::array<e_event_reason, EVENT_ACTION_MAX> outcome_reasons;
    uint16_t parent_phrase;
    std::array<uint16_t, 4> reasons;
    uint16_t first_reason() const;

    void remember_cause(const event_ph_t& cause);
    bool has_cause() const { return parent_item || parent_amount || parent_city; }
    int cause_city() const { return parent_city - 1; }

    void set_param(pcstr name, int param);

    game_date_t date() const { return {time.year, time.month}; }
    void archive_load(archive arch);
};
ANK_CONFIG_STRUCT(event_ph_t, type, time, item, amount, tag_id, months_initial, location_fields, route_fields, reasons,
  sender_faction, event_trigger_type, on_completed_action, on_refusal_action, on_too_late_action, on_defeat_action,
  subtype, city_id, invasion_attack_target)

constexpr int MAX_EVENTS = 150;

struct events_data_t {
    svector<event_ph_t, MAX_EVENTS> event_list;
};

// OG event_helpers.c scenario_event_is_running / scenario_event_months_left for an invasion event.
bool scenario_invasion_is_running(const event_ph_t& e);
int scenario_invasion_months_left(const event_ph_t& e);
// OG scenario_event_process_invasion messages for an invasion event `e` (item = invader, months_initial set):
// the warning due `months_since` months after its date (returns its slot, -1 = none), and the attack alert.
int scenario_invasion_post_warning(const event_ph_t& e, int months_since);
void scenario_invasion_post_attack_alert(const event_ph_t& e, int invasion_sequence);

struct mission_id_t;
struct editor_request;
struct city_message_gift;
class building;
class figure;
class tile2i;
enum e_building_type : uint16_t;
struct event_manager_t {
    int16_t events_count();
    const event_ph_t* at(int id) const;
    event_ph_t* at(int id);

    void execute_event(int tag);
    void process_active_request(int id);
    void process_gift(event_ph_t& event);
    // OG gift_buttons.c: the reply to a gift message; false when the gift no longer takes it.
    bool gift_reply(int event_id, e_gift_button button);

    void process_event(int id, bool via_event_trigger, int chain_action_parent, int caller_event_id = -1);
    bool fire_chain(int tag);
    void process_event_city_under_siege(const event_ph_t& event, int caller_event_id);
    void process_event_distant_battle(const event_ph_t& event, int caller_event_id);
    void process_events();
    void process_random_events();
    void process_invasions();
    void process_invasion(event_ph_t &event);
    // OG city/kingdom.c city_emperor_update, tick 4 of each day: at Kingdom rating 0 the first
    // favour invasion is sent now and rests 12 months.
    void update_kingdom_favour();
    bool invasion_runs_og(const event_ph_t& e);
    // Per sim tick: the blood river sweep (earthquakes: scenario_earthquake_process).
    void update_tick();
    bool blood_river_sweep_active() const;
    bool any_invasion_running() const;
    bool favour_invasion_fired() const;

    bool is_disposable(const event_ph_t& e) const;
    bool is_finished(const event_ph_t& e) const;
    bool is_repeated_template(const event_ph_t& e) const;
    bool is_referenced(const event_ph_t& e) const;
    int oldest_spent_event(int keep_id) const;
    void release_event(int id);
    event_ph_t* add_event(int keep_id = -1);
    event_ph_t* create(const event_ph_t* master, const event_ph_t* parent, e_event_trigger_type trigger_type);
    void chain(const event_ph_t& master, const event_ph_t& cause, int outcome);
    bool is_valid_event_index(int id);
    static int event_city(const event_ph_t& event);

    xstring msg_text(int group_id, int index);
    void load_mission_metadata(const mission_id_t &missionid);
    void load_custom_map_events(const mission_id_t& missionid);

    event_ph_t* create_good_request(int tag, e_resource r, int amount, int months_initial, int8_t subtype = 0,
      e_event_trigger_type trigger = EVENT_TRIGGER_ONCE, int8_t city_id = -1);
    void create_pharaoh_gift(int tag, e_resource r, int amount);
    void create_foreign_army_attack_warning(int tag, int8_t sender_faction, int months_initial = 0,
                                            int invader = 0);
    // EVENT_TYPE_INVASION created at run time; same fields as a mission events[] entry. Returns the event id.
    struct invasion_event_desc {
        int tag = 0;
        e_event_trigger_type trigger = EVENT_TRIGGER_ONCE;
        int year = 0;  // years since start; for ONLY_VIA templates the delay in months
        int month = 0;
        int invader = EVENT_INVADER_ENEMY;
        int amount = 0;
        int months_initial = 0;
        int route = 0;
        int empire_route = 0; // OG scenario_event.invasion: the route its marker walks on the empire map
        int8_t attack_target = EVENT_ATTACK_TARGET_RANDOM;
    };
    int create_invasion(const invasion_event_desc &desc);
    void create_distant_battle(int tag, pcstr city, vec2i pos);
    void win_distant_battle(int tag, pcstr city, vec2i pos);
    event_ph_t* create_chain_event(int tag, e_event_type type, int amount, e_resource resource = RESOURCE_NONE,
      int8_t subtype = 0, int8_t city_id = -1, e_event_trigger_type trigger = EVENT_TRIGGER_ONLY_VIA_EVENT);

    void set_request_location_fields(int tag, int16_t l1, int16_t l2, int16_t l3, int16_t l4);
    void set_request_reasons(int tag, uint16_t r1, uint16_t r2, uint16_t r3, uint16_t r4);
    void set_request_image(int tag, xstring image);
    void set_request_sender_faction(int tag, int8_t sender_faction);
    void set_request_param(int tag, pcstr name, int param);
    void set_request_completed_action(int master_tag, int slave_tag);
    void set_request_refusal_action(int master_tag, int slave_tag);
    void set_request_too_late_action(int master_tag, int slave_tag);
    void set_request_defeat_action(int master_tag, int slave_tag);

    // Editor UI slots 0..19 ↔ EVENT_TYPE_REQUEST with tag 8000+slot (in-memory buffer).
    // Campaign SoT remains mission JS; ED4b will export/sidecar rather than map chunk.
    static constexpr int editor_request_slots = 20;
    void clear_for_editor();
    void editor_request_get(int slot, struct editor_request *out) const;
    void editor_request_save(int slot, const struct editor_request *in);
    void editor_request_delete(int slot);
    static event_ph_t* find_event_by_tag(int tag);
    static event_ph_t* find_outcome_by_tag(int tag);

private:
    enum class e_disaster_destroy_mode { collapse, flood };

    static events_data_t& scenario_events_data();
    static void editor_reindex_events();
    static void editor_ensure_header();
    static int editor_request_tag(int slot);
    static int editor_request_event_id(int slot);
    static void editor_fill_from_event(const event_ph_t& e, editor_request* out);
    static void editor_apply_to_event(event_ph_t& e, const editor_request* in, int event_id, int tag_id);
    static void update_randomized_values(event_ph_t& event);
    static bool uses_trade_city(e_event_type type);
    static void inherit_route(event_ph_t& child, const event_ph_t& parent);
    static void rearm(event_ph_t& event);
    static building* destroy_disaster_buildings(e_building_type type, int amount, e_disaster_destroy_mode mode);
    static bool hailstorm_hits_as_fighter(figure* f);
    static void city_hailstorm_start();
    static int nearest_water_distance(tile2i t, const std::vector<tile2i>& water, int limit);
    static bool map_figure_chain_has(tile2i tile, int figure_id);
    static void city_blood_river_start(event_ph_t& event);
    static event_ph_t city_message_event(const event_ph_t& event, int city_id);
    static int gift_store_anywhere(e_resource resource, int amount, bool count_only);
    static int gift_room(const event_ph_t& e);
    static void gift_post(event_ph_t& e, int body_p, int body_c, city_message_gift gift);
    static void gift_offer(event_ph_t& e, int room, bool last, e_gift_state offered, e_gift_state not_offered);
    static void gift_finish(event_ph_t& e);
    static void gift_start(event_ph_t& e);
    static void invasion_attack(event_ph_t& e);
    static void raise_wages();
    static void lower_wages();
    static void disrupt_land_trade();
    static void disrupt_sea_trade();
    static void contaminate_water();
    static void destroy_copper_mine();
    static void destroy_clay_pit();
};