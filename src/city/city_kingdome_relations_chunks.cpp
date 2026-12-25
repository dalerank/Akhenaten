#include "city/city_kingdome_relations_chunks.h"

#include "city/city_kingdome_relations.h"
#include "io/io_buffer.h"
#include "game/game_environment.h"

#include <cstdint>

namespace {
    template <int V>
    struct city_kingdome_layout;

    template <>
    struct city_kingdome_layout<203> {
        static constexpr int size = 117;

        uint8_t salary_amount;
        uint8_t salary_rank;
        uint16_t campaign_carry_personal_savings;
        int32_t debt_state;
        int32_t months_in_debt;
        uint8_t rating_cap;
        uint16_t invasion_duration_day_countdown;
        int8_t invasion_warnings_given;
        int32_t invasion_days_until_invasion;
        uint8_t invasion_retreat_message_shown;
        uint8_t invasion_favour_only;
        uint8_t invasion_cheated;
        int32_t invasion_count;
        int32_t invasion_size;
        uint16_t invasion_soldiers_killed;
        int32_t rating;
        uint8_t player_rank;
        uint16_t personal_savings;
        int32_t months_since_gift;
        int32_t gift_overdose_penalty;
        int8_t kingdom_salary_penalty;
        int8_t kingdom_milestone_penalty;
        int8_t kingdom_ignored_request_penalty;
        uint8_t rating_last_year;
        uint8_t kingdom_change;
        xstring player_name_adversary;
        xstring player_name;

        void load(io_buffer* iob) {
            iob->bind_u8(salary_amount);
            iob->bind_u8(salary_rank);
            iob->bind_u16(campaign_carry_personal_savings);
            iob->bind_i32(debt_state);
            iob->bind_i32(months_in_debt);
            iob->bind_u8(rating_cap);
            iob->bind_u16(invasion_duration_day_countdown);
            iob->bind_i8(invasion_warnings_given);
            iob->bind_i32(invasion_days_until_invasion);
            iob->bind_u8(invasion_retreat_message_shown);
            iob->bind_u8(invasion_favour_only);
            iob->bind_u8(invasion_cheated);
            iob->bind_i32(invasion_count);
            iob->bind_i32(invasion_size);
            iob->bind_u16(invasion_soldiers_killed);
            iob->bind_i32(rating);
            iob->bind_u8(player_rank);
            iob->bind_u16(personal_savings);
            iob->bind_i32(months_since_gift);
            iob->bind_i32(gift_overdose_penalty);
            iob->bind_i8(kingdom_salary_penalty);
            iob->bind_i8(kingdom_milestone_penalty);
            iob->bind_i8(kingdom_ignored_request_penalty);
            iob->bind_u8(rating_last_year);
            iob->bind_u8(kingdom_change);
            iob->bind(BIND_SIGNATURE_XSTR, player_name_adversary, MAX_PLAYER_NAME);
            iob->bind(BIND_SIGNATURE_XSTR, player_name, MAX_PLAYER_NAME);
            verify_no_crash(iob->get_offset() == size);
        }

        void upgrade() const {
            auto& kingdome = city_kingdome();
            kingdome.salary_amount = salary_amount;
            kingdome.salary_rank = salary_rank;
            kingdome.campaign_carry_personal_savings = campaign_carry_personal_savings;
            kingdome.bailout_taken = debt_state != 0 ? 1 : 0;
            kingdome.bailout_refused_message_shown = 0;
            kingdome.years_in_debt = 0;
            kingdome.months_in_debt = months_in_debt;
            kingdome.rating_cap = rating_cap;
            kingdome.invasion.duration_day_countdown = invasion_duration_day_countdown;
            kingdome.invasion.warnings_given = invasion_warnings_given;
            kingdome.invasion.days_until_invasion = invasion_days_until_invasion;
            kingdome.invasion.retreat_message_shown = invasion_retreat_message_shown;
            kingdome.invasion.favour_only = invasion_favour_only;
            kingdome.invasion.cheated = invasion_cheated;
            kingdome.invasion.count = invasion_count;
            kingdome.invasion.size = invasion_size;
            kingdome.invasion.soldiers_killed = invasion_soldiers_killed;
            kingdome.rating = (uint8_t)rating;
            kingdome.player_rank = (int8_t)player_rank;
            kingdome.personal_savings = personal_savings;
            kingdome.months_since_gift = months_since_gift;
            kingdome.gift_overdose_penalty = gift_overdose_penalty;
            kingdome.kingdom_salary_penalty = kingdom_salary_penalty;
            kingdome.kingdom_milestone_penalty = kingdom_milestone_penalty;
            kingdome.kingdom_ignored_request_penalty = kingdom_ignored_request_penalty;
            kingdome.rating_last_year = rating_last_year;
            kingdome.kingdom_change = (e_rating_change)kingdom_change;
            kingdome.player_name_adversary = player_name_adversary;
            kingdome.player_name = player_name;
        }
    };
} // namespace

void city_kingdome_chunk::bind_data(io_buffer* iob) {
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().salary_amount);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().salary_rank);
    iob->bind_i32(city_kingdome().campaign_carry_personal_savings);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().bailout_taken);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().bailout_refused_message_shown);
    iob->bind(BIND_SIGNATURE_INT16, &city_kingdome().years_in_debt);
    iob->bind(BIND_SIGNATURE_INT32, &city_kingdome().months_in_debt);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().rating_cap);
    iob->bind(BIND_SIGNATURE_UINT16, &city_kingdome().invasion.duration_day_countdown);
    iob->bind(BIND_SIGNATURE_INT8, &city_kingdome().invasion.warnings_given);
    iob->bind(BIND_SIGNATURE_INT32, &city_kingdome().invasion.days_until_invasion);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().invasion.retreat_message_shown);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().invasion.favour_only);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().invasion.cheated);
    iob->bind(BIND_SIGNATURE_INT32, &city_kingdome().invasion.count);
    iob->bind(BIND_SIGNATURE_INT32, &city_kingdome().invasion.size);
    iob->bind(BIND_SIGNATURE_UINT16, &city_kingdome().invasion.soldiers_killed);
    iob->bind(BIND_SIGNATURE_INT32, &city_kingdome().rating);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().player_rank);
    iob->bind_i32(city_kingdome().personal_savings);
    iob->bind(BIND_SIGNATURE_INT32, &city_kingdome().months_since_gift);
    iob->bind(BIND_SIGNATURE_INT32, &city_kingdome().gift_overdose_penalty);
    iob->bind(BIND_SIGNATURE_INT8, &city_kingdome().kingdom_salary_penalty);
    iob->bind(BIND_SIGNATURE_INT8, &city_kingdome().kingdom_milestone_penalty);
    iob->bind(BIND_SIGNATURE_INT8, &city_kingdome().kingdom_ignored_request_penalty);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().rating_last_year);
    iob->bind(BIND_SIGNATURE_UINT8, &city_kingdome().kingdom_change);
    iob->bind(BIND_SIGNATURE_XSTR, city_kingdome().player_name_adversary, MAX_PLAYER_NAME);
    iob->bind(BIND_SIGNATURE_XSTR, city_kingdome().player_name, MAX_PLAYER_NAME);
    verify_no_crash(iob->get_offset() == city_kingdome_chunk::size);
}

void city_kingdome_chunk::load_layout(io_buffer* iob, int) {
    city_kingdome_layout<203> layout{};
    layout.load(iob);
    layout.upgrade();
}
