#pragma once

#include <array>
#include <cstdint>
#include "core/runtime_item.h"
#include "city/constants.h"
#include "core/archive.h"
#include "game/difficulty.h"

enum e_player_rank {
    PLAYER_RANK_PHARAOH = 10,
};

enum e_debt_penalty_shape {
    DEBT_PENALTY_YEARS = 10,
};

struct event_send_gift_to_kingdome { int gift_size; };
struct event_kingdome_update_gifts { int personal_savings; };
struct event_player_set_salary {
    int rank;
};
struct event_player_set_donation_amount {
    int amount;
};
struct event_player_donate_to_city {
    int amount;
};

struct debt_penalty_t {
    e_difficulty difficulty;
    svector<int, DEBT_PENALTY_YEARS> penalty_by_years_in_debt;
    xstring hint;
};
ANK_CONFIG_STRUCT(debt_penalty_t, difficulty, penalty_by_years_in_debt, hint)

struct city_kingdome_t {
    int32_t months_since_gift;
    int32_t gift_overdose_penalty;

    int32_t months_in_debt;
    int16_t years_in_debt;
    uint8_t bailout_taken;
    uint8_t bailout_refused_message_shown;
    uint8_t rating;
    uint8_t rating_last_year;
    uint8_t rating_cap;

    int8_t player_rank;
    e_rating_change kingdom_change;
    uint8_t salary_rank;
    uint8_t salary_amount;
    int8_t kingdom_salary_penalty;
    int32_t donate_amount;
    int32_t personal_savings;

    struct gift_t {
        int32_t item;
        int32_t cost;
    };
    std::array<gift_t, 3> gifts;
    int32_t chosen_gift;

    // Savings carried over from the previous campaign mission
    //  survives pre_load and is applied on next mission start
    int32_t campaign_carry_personal_savings;
    xstring player_name_adversary;
    xstring player_name;
    // Temp storage for carrying over player name to next campaign mission
    xstring campaign_player_name;
    int8_t kingdom_milestone_penalty;
    int8_t kingdom_ignored_request_penalty;

    struct {
        int32_t count;
        int32_t size;
        int32_t soldiers_killed;
        int32_t warnings_given;
        int32_t days_until_invasion;
        int32_t duration_day_countdown;
        int32_t retreat_message_shown;
        // 1 = mission favour / scenario KNGDOME (no Caesar respect on wipe). Saved in former pad byte.
        uint8_t favour_only;
        // 1 = console force_attack — skip pause/retreat. Saved in former pad byte after favour_only.
        uint8_t cheated;
    } invasion;

    void mark_soldier_killed();
    // Clear size/kills after player wipe; Caesar respect unless favour_only.
    void finish_army_defeated();

    void change(int amount);
    void lose_savings(int amount);
    void update_explanation();
    void reduce_missed_request(int penalty);
    void increase_success_request(int value);
    void increase_blessing_god(int value);
    void reduce_god_wrath(int value);

    void on_post_load();
    void reset();

    void load_scenario(int rank, int load_type);
    void update_bailout();
    void update_debt_months();
    int debt_penalty(int years) const;
    void process_invasion();
    void update();
    // Caesar wrath / console attack: count++, zeros days_until_invasion, enables respect popups.
    // cheated=true skips pause/retreat (console).
    void begin_invasion(int size, bool cheated);
    // Mission favour / scenario KNGDOME wave: size+duration for kill tally (no Caesar respect).
    // Does not bump invasion.count or reset days_until_invasion. Pause/retreat are Caesar-only.
    void begin_favour_army(int size);
    // Console / ATTACK_TYPE_KINGDOME. Returns false if spawn failed (no begin_invasion).
    bool force_attack(int size);
    void advance_month();
    void advance_year();
    struct static_params {
        svector<int, 16> salary_ranks;
        svector<uint8_t, 4> gift_relation_change_first;
        svector<uint8_t, 4> gift_relation_change_second;
        svector<uint8_t, 4> gift_relation_change_third;
        svector<uint8_t, 4> gift_relation_change_last;
        uint8_t months_since_gift_locker;
        svector<int8_t, 8> tribute_not_paid_years_penalty;
        int8_t player_salary_above_king_penalty;
        int8_t player_salary_less_king_promotion;
        svector<debt_penalty_t, DIFFICULTY_MAX> debt_kingdom_penalties;
        int8_t yearly_decay;
        int8_t yearly_decay_from_mission;
        int8_t yearly_profit_bonus;
        int8_t ra_complex_yearly_bonus;
    };

    static const static_params &params();
};

city_kingdome_t& city_kingdome();
ANK_CONFIG_PROPERTY(city_kingdome_t, salary_rank, player_rank, kingdom_change, kingdom_salary_penalty,
  kingdom_milestone_penalty, kingdom_ignored_request_penalty)

ANK_CONFIG_STRUCT(city_kingdome_t::static_params, salary_ranks, gift_relation_change_first, gift_relation_change_second,
  gift_relation_change_third, gift_relation_change_last, months_since_gift_locker, tribute_not_paid_years_penalty,
  player_salary_above_king_penalty, player_salary_less_king_promotion, debt_kingdom_penalties, yearly_decay,
  yearly_decay_from_mission, yearly_profit_bonus, ra_complex_yearly_bonus)