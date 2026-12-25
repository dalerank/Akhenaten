#pragma once

#include <cstdint>

#include "core/archive.h"
#include "game/difficulty.h"

class building_house;

enum e_finance_request_type {
    efinance_request_none = 0,
    efinance_request_festival,
    efinance_request_kigdome,
    efinance_request_disasters,
    efinance_request_import,
    efinance_request_export,
    efinance_request_personal_salary,
    efinance_request_gold_delivered,
    efinance_request_tax_collected,
    efinance_request_construction,

    efinance_request_max
};

struct event_finance_changed { int value; };
struct event_finance_donation {
    int amount;
    static constexpr bool immediate = true;
};

struct event_finance_change_wages { int value; };
struct event_finance_change_tax { int value; };
struct event_finance_request {
    e_finance_request_type type;
    int deben;
    static constexpr bool immediate = true;
};

enum e_finance_value {
    e_finance_value_gold_delivered = 0,

    e_finance_value_max
};

struct finance_overview {
    struct income_t {
        int taxes;
        int32_t exports;
        int32_t gold_delivered;
        int donated;
        int total;
    } income;

    struct expenses_t {
        int32_t imports;
        int32_t wages;
        int32_t construction;
        int32_t interest;
        int32_t salary;
        int32_t stolen;
        int32_t tribute;
        int32_t festivals;
        int32_t kingdome;
        int32_t disasters;
        int total;

        int requests_and_festivals() const { return festivals + kingdome + disasters; }
    } expenses;

    int net_in_out;
    int balance;
};
ANK_CONFIG_PROPERTY(finance_overview,
    net_in_out, balance)

ANK_CONFIG_PROPERTY(finance_overview::income_t,
    taxes, exports, donated, gold_delivered, total)

ANK_CONFIG_PROPERTY(finance_overview::expenses_t, imports, wages, construction, interest, salary, stolen, tribute,
  festivals, kingdome, disasters, total)

struct palace_treasury_shares_t {
    int tax_collector_weight = 2;
    int courthouse_weight = 3;
    int palace_weight = 50;
};
ANK_CONFIG_STRUCT(palace_treasury_shares_t, tax_collector_weight, courthouse_weight, palace_weight)
extern palace_treasury_shares_t palace_treasury_shares;

struct finance_rules_t {
    int ra_complex_interest_reduction;
};
ANK_CONFIG_STRUCT(finance_rules_t, ra_complex_interest_reduction)
extern finance_rules_t finance_rules;

struct city_finance_t {
    int8_t wages;
    int8_t wages_kingdome;
    finance_overview last_year;
    finance_overview this_year;
    int32_t interest_so_far;
    int32_t salary_so_far;
    int32_t wages_so_far;
    int32_t wages_grain_deben_so_far;
    int32_t wages_grain_deben_last_year;
    int32_t cheated_money;
    bool tribute_not_paid_last_year;
    uint8_t tribute_not_paid_total_years;
    int32_t wage_rate_paid_this_year;
    int32_t wage_rate_paid_last_year;
    int32_t crimes_this_month;
    int32_t gold_stolen_this_month;

    int treasury() const { return _treasury; }
    void init_funds(int amount);
    void restore_treasury(int value) { _treasury = value; }
    void collect_taxes(int amount) { change_treasury(amount); }
    void set_tax_income_this_year(int amount) { this_year.income.taxes = amount; }
    void close_tax_year(int amount) { last_year.income.taxes = amount; }

    static void subscribe_events();

    void init();
    bool is_out_of_money() const;
    int interest_rate() const;
    void advance_month();
    void pay_monthly_wages();
    void advance_year();
    void change_wages(int amount);
    int raise_wages_kingdome();
    int lower_wages_kingdome();
    void process_stolen(int stolen);
    void record_stolen(int stolen);
    void apply(e_finance_request_type type, int deben);
    void donate(int amount);
    void cheat_add_money(int amount);
    finance_overview this_year_view() const;
    finance_overview last_year_view() const;
    void calculate_totals();
    void distribute_treasury();
    void reset();

private:
    friend struct city_finance_chunk;

    int32_t _treasury;

    void change_treasury(int delta);
    void pay_monthly_interest();
    void pay_monthly_salary();
    void copy_amounts_to_last_year();
    void pay_tribute();
};

city_finance_t& city_finance();