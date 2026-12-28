#pragma once

#include "core/xstring.h"
#include <cstdint>
#include <vector>

enum e_mesage_category {
    MESSAGE_CAT_RIOT = 0,
    MESSAGE_CAT_FIRE = 1,
    MESSAGE_CAT_COLLAPSE = 2,
    MESSAGE_CAT_RIOT_COLLAPSE = 3,
    MESSAGE_CAT_BLOCKED_DOCK = 4,
    MESSAGE_CAT_WORKERS_NEEDED = 8,
    MESSAGE_CAT_TUTORIAL3 = 9,
    MESSAGE_CAT_NO_WORKING_DOCK = 10,
    MESSAGE_CAT_FISHING_BLOCKED = 11,
    MESSAGE_CAT_HEALTH_PROBLEM = 12,
    MESSAGE_CAT_MONUMENTS = 13,

    MESSAGE_CAT_SIZE = 20,
};

// OG Cleopatra Options → Popup Messages (lang group 310, ids 2..13).
// Bit i in gameopt_popup_messages = show as top banner instead of modal.
enum e_popup_message_category : int8_t {
    POPUP_MSG_NONE = -1,
    POPUP_MSG_FLOOD = 0,
    POPUP_MSG_POPULATION = 1,
    POPUP_MSG_COMPLIANCE = 2,
    POPUP_MSG_KINGDOM = 3,
    POPUP_MSG_FESTIVALS = 4,
    POPUP_MSG_MINOR_BLESSINGS = 5,
    POPUP_MSG_PRICE = 6,
    POPUP_MSG_TRADE_LEVEL = 7,
    POPUP_MSG_WAGE = 8,
    POPUP_MSG_DISEASE = 9,
    POPUP_MSG_MALARIA = 10,
    POPUP_MSG_EMPLOYEES = 11,

    POPUP_MSG_MAX = 12
};

void popup_messages_add_category(e_popup_message_category cat, pcstr hint, const std::vector<xstring>& messages);
e_popup_message_category popup_message_category_for_key(xstring message_key);
bool popup_messages_want_banner(e_popup_message_category cat);
void popup_messages_set_banner(e_popup_message_category cat, bool banner);
bool popup_messages_bit_set(e_popup_message_category cat);

enum e_message_advisor {
    MESSAGE_ADVISOR_NONE = 0,
    MESSAGE_ADVISOR_LABOR = 1,
    MESSAGE_ADVISOR_TRADE = 2,
    MESSAGE_ADVISOR_POPULATION = 3,
    MESSAGE_ADVISOR_IMPERIAL = 4,
    MESSAGE_ADVISOR_MILITARY = 5,
    MESSAGE_ADVISOR_HEALTH = 6,
    MESSAGE_ADVISOR_RELIGION = 7,
};

enum e_message_type {
    MESSAGE_TEMPLATE_GIFT = 132,
    MESSAGE_TEMPLATE_ATTACK_ALERT = 133,
    MESSAGE_TEMPLATE_MONUMENT_CONGRATZ = 146,
    MESSAGE_TEMPLATE_EARTHQUAKE = 261,
    MESSAGE_TEMPLATE_CITY_SAVED = 262,
    MESSAGE_TEMPLATE_DISTANT_BATTLE_WON = 263,
    MESSAGE_TEMPLATE_LAND_TRADE_PROBLEM = 264,
    MESSAGE_TEMPLATE_SEA_TRADE_PROBLEM = 265,
    MESSAGE_TEMPLATE_TRADE_CITY_UNDER_SIEGE = 266,
    MESSAGE_TEMPLATE_CITY_UNDER_ATTACK = 267,
    MESSAGE_TEMPLATE_WAGE_INCREASE = 268,
    MESSAGE_TEMPLATE_WAGE_DECREASE = 269,
    MESSAGE_TEMPLATE_CONTAMINATED_WATER = 270,
    MESSAGE_TEMPLATE_GOLD_MINE_CAVEIN = 271,
    MESSAGE_CLAY_PIT_CAVEIN = 272,
    MESSAGE_TEMPLATE_DISTANT_BATTLE = 273,
    MESSAGE_TEMPLATE_DEMAND_INCREASE = 274,
    MESSAGE_TEMPLATE_DEMAND_DECREASE = 275,
    MESSAGE_TEMPLATE_FESTIVAL = 276,
    MESSAGE_TEMPLATE_CONSTR_PROJECT = 277,
    MESSAGE_TEMPLATE_PRICE_INCREASE = 278,
    MESSAGE_TEMPLATE_PRICE_DECREASE = 279,
    MESSAGE_TEMPLATE_FOREIGN_CITY_FALLS = 338,
    MESSAGE_TEMPLATE_FOREIGN_CITY_CONQUERED = 339,

    MESSAGE_TUTORIAL_SOLDIERS_AND_FORT = 245 - 99,
    MESSAGE_TUTORIAL_REQUESTS_FROM_OTHER_CITIES = 251 - 99,
    MESSAGE_TUTORIAL_FIRE_IN_THE_VILLAGE = 252 - 99,
    MESSAGE_TUTORIAL_COLLAPSED_BUILDING = 253 - 99,
    MESSAGE_TUTORIAL_MONUMENTS_AND_MORE = 257 - 99,
    MESSAGE_TUTORIAL_TRADE_WITH_OTHER_CITIES = 260 - 99,

    MESSAGE_SMALL_BLESSING_OSIRIS = 321 - 99,
    MESSAGE_CURSE_OSIRIS_NOEFFECT = 337 - 99,

    MESSAGE_SMALL_BLESSING_RA_1 = 322 - 99,
    MESSAGE_SMALL_BLESSING_RA_2 = 331 - 99,
    MESSAGE_CURSE_RA_1 = 280 - 99,
    MESSAGE_CURSE_RA_2 = 332 - 99,
    MESSAGE_CURSE_RA_3 = 333 - 99,
    MESSAGE_CURSE_RA_NOEFFECT = 336 - 99,

    MESSAGE_BLESSING_PTAH = 297 - 99,
    MESSAGE_BLESSING_PTAH_NOEFFECT = 145 - 99,
    MESSAGE_SMALL_BLESSING_PTAH = 323 - 99,

    MESSAGE_BLESSING_BAST = 299 - 99,
    MESSAGE_SMALL_BLESSING_BAST = 325 - 99,
    MESSAGE_CURSE_BAST_NOEFFECT = 335 - 99,

    MESSAGE_FLOOD_MEDIOCRE = 342 - 99,
    MESSAGE_FLOOD_POOR = 343 - 99,
};

struct city_message {
    int sequence;
    uint16_t MM_text_id;
    int year;
    int month;
    int param1;
    int param2;
    bool is_read;
    //
    int16_t eventmsg_body_id;
    int16_t eventmsg_title_id;
    int16_t sender_faction;
    int req_city;

    int req_amount;
    int req_resource;
    uint8_t req_months_left;
    int unk_07;

    int eventmsg_phrase_id;
    int req_city_past;
    int delivered_amount;
    uint8_t gift_buttons;
    bool hide_img;

    int req_amount_past;
    int req_resource_past;
    int unk_11a_i8;
    uint8_t god;
    uint16_t background_img;
    uint16_t help_text_id;
    pcstr src_location = nullptr;
};

constexpr int MAX_MESSAGES = 1000;
constexpr int MAX_MESSAGES_QUEUE = 20;

struct messages {
    enum {
        IMAGE_FROM_SCHEME = 0xffff
    };
    static void popup(xstring message_id, int param1, int param2);
    static void god(int god, xstring message_id);
};

struct event_message { bool use_popup; xstring message_id; int param1; int param2; pcstr src_location; };
struct event_message_god { int god; xstring message_id; };
struct event_message_population { bool use_popup; xstring message_id; };

inline void describe_into(bstring256 &s, const event_message &ev) {
    s.printf("message %s", ev.message_id.c_str());
}

struct event_ph_t;

// OG city_message phrases[EVENT_PHRASE_DELIVERED_AMOUNT] / [EVENT_PHRASE_BUTTONS] (gift replies).
struct city_message_gift {
    int delivered_amount = 0;
    uint8_t buttons = 0;
};

struct message_manager_t {
    city_message messages[MAX_MESSAGES];

    int queue[20];
    int consecutive_message_delay;

    int next_message_sequence;
    uint16_t total_messages;
    uint16_t reserved_1;
    uint16_t current_message_id;
    uint16_t reserved_2;
    uint16_t reserved_3;
    uint16_t reserved_4;
    uint16_t reserved_5;
    uint8_t reserved_6;
    uint8_t reserved_7;

    union population_shown_u {
        uint16_t popmiles;
        uint16_t pop100 : 1;
        uint16_t pop500 : 1;
        uint16_t pop1000 : 1;
        uint16_t pop2000 : 1;
        uint16_t pop3000 : 1;
        uint16_t pop5000 : 1;
        uint16_t pop10000 : 1;
        uint16_t pop15000 : 1;
        uint16_t pop20000 : 1;
        uint16_t pop25000 : 1;
    } population_shown;

    int message_count[MESSAGE_CAT_SIZE];
    int message_delay[MESSAGE_CAT_SIZE];

    uint32_t last_sound_time[MESSAGE_CAT_RIOT_COLLAPSE + 1];

    int problem_count;
    int problem_index;
    uint32_t problem_last_click_time;

    short scroll_position;
    bool should_play_sound = true;

    void init();
    void subscribe_events();
    void init_problem_areas();
    int new_message_id();
    void withdraw_gift(int event_id);

    // Slot + base fields + sequence. Returns message index, or -1 on failure.
    int alloc_message(xstring template_id);

    city_message& post_common(bool use_popup, xstring message, int param1, int param2, int god, int bg_img);
    void post_full(bool use_popup, xstring template_id, const event_ph_t* event, int parent_event_id, int title_id,
      int body_id, int phrase_id, int param1, int param2, e_popup_message_category popup_cat = POPUP_MSG_NONE,
      city_message_gift gift = {});
    city_message& post_with_popup_delay(e_mesage_category category, bool use_popup, xstring message, int param1,
      short param2);
    void post_with_message_delay(e_mesage_category category, int use_popup, xstring message_type, int delay);

    void disable_sound_for_next_message();
    void apply_sound_interval(int category);
    // Open archive entry as modal dialog (used by message-banner click, I1).
    void mark_shown(int index);
    void enqueue(int sequence);
    int find_index_by_sequence(int sequence);
    int take_queued();
    void sort_and_compact();

    int get_text_id(int message_id);

    void reset_category_count(e_mesage_category category);
    void increase_category_count(e_mesage_category category);
    int get_category_count(e_mesage_category category);
    void decrease_delays();

    bool mark_population_shown(int population);

    const city_message& get(int message_id) const;
    void mark_read(int message_id);
    void remove(int message_id);
    int count();

    int problem_area_count();
    int next_problem_area_grid_offset();

    void clear_scroll();
    int get_scroll_position();
    void set_scroll_position(int scroll_position);

private:
    void show_message_banner_for_index(int index);
    void apply_popup_delivery(bool use_popup, e_popup_message_category popup_cat, int message_index,
      xstring sound_template_key);
};

message_manager_t& message_manager();

struct event_city_message_popup {
    int index;
};
