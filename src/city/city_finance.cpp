#include "city_finance.h"
#include "io/chunk_serializer.h"
#include "core/xvalue.h"
#include "city/city_finance_chunks.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "core/app_module.h"
#include "city/city.h"
#include "game/sim_schedule.h"

#include "core/svector.h"
#include "building/building.h"
#include "building/building_house.h"
#include "buildings.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_population.h"
#include "city/city_taxes.h"
#include "city/city_temple_complexes.h"
#include "game/game_events.h"
#include "core/calc.h"
#include "game/difficulty.h"
#include "game/game_config.h"
#include "core/random.h"
#include "figure/figure.h"
#include "building/building_mansion.h"
#include "city/city_resource.h"
#include "empire/trade_prices.h"
#include "game/resource.h"
#include "js/js_register.h"
#include "scenario/scenario.h"

#include <map>

using e_finance_value_tokens_t = token_holder<e_finance_value, e_finance_value_gold_delivered, e_finance_value_max>;
const e_finance_value_tokens_t ANK_CONFIG_ENUM(e_finance_value_tokens);

using e_finance_request_type_tokens_t = token_holder<e_finance_request_type, efinance_request_none, efinance_request_max>;
const e_finance_request_type_tokens_t ANK_CONFIG_ENUM(e_finance_request_type_tokens);

palace_treasury_shares_t ANK_VARIABLE(palace_treasury_shares);
finance_rules_t ANK_VARIABLE(finance_rules);

void city_finance_t::init() {
    wages_kingdome = 30;
    wages = 30;
}

void city_finance_t::subscribe_events() {
    events::subscribe([](event_finance_donation ev) { city_finance().donate(ev.amount); });

    events::subscribe([](event_finance_request ev) { city_finance().apply(ev.type, ev.deben); });

    events::subscribe([](event_finance_change_wages ev) {
        auto& finance = city_finance();
        finance.change_wages(ev.value);
        finance.calculate_totals();
    });
}

void city_finance_t::change_wages(int amount) {
    wages += amount;
    wages = calc_bound(wages, 0, 100);
}

int city_finance_t::raise_wages_kingdome() {
    if (wages_kingdome >= 45)
        return 0;

    wages_kingdome += 1 + (random_byte_alt() & 3);
    if (wages_kingdome > 45)
        wages_kingdome = 45;

    return 1;
}

int city_finance_t::lower_wages_kingdome() {
    if (wages_kingdome <= 5)
        return 0;

    wages_kingdome -= 1 + (random_byte_alt() & 3);
    return 1;
}

bool city_finance_t::is_out_of_money() const {
    return (_treasury <= -5000);
}

void city_finance_t::process_stolen(int stolen) {
    change_treasury(-stolen);
    record_stolen(stolen);
}

void city_finance_t::record_stolen(int stolen) {
    this_year.expenses.stolen += stolen;
    crimes_this_month++;
    gold_stolen_this_month += stolen;
}

finance_overview city_finance_t::this_year_view() const {
    finance_overview year = this_year;
    year.income.taxes = city_taxes().yearly_collected();
    year.expenses.wages = wages_so_far;
    year.expenses.interest = interest_so_far;
    year.expenses.salary = salary_so_far;
    year.expenses.tribute = 0;

    year.income.total = year.income.donated + year.income.taxes + year.income.exports + year.income.gold_delivered;
    year.expenses.total = year.expenses.stolen + year.expenses.salary + year.expenses.interest
                          + year.expenses.construction + year.expenses.wages + year.expenses.imports
                          + year.expenses.festivals + year.expenses.kingdome + year.expenses.disasters;
    year.net_in_out = year.income.total - year.expenses.total;
    year.balance = last_year.balance + year.net_in_out;
    return year;
}

finance_overview city_finance_t::last_year_view() const {
    finance_overview year = last_year;
    year.net_in_out = year.income.total - year.expenses.total;
    return year;
}

void city_finance_t::calculate_totals() {
    this_year = this_year_view();
    last_year.net_in_out = last_year_view().net_in_out;
}

void city_finance_t::apply(e_finance_request_type type, int deben) {
    switch (type) {
    case efinance_request_festival:
        change_treasury(-deben);
        this_year.expenses.festivals += deben;
        break;

    case efinance_request_kigdome:
        change_treasury(-deben);
        this_year.expenses.kingdome += deben;
        break;

    case efinance_request_disasters:
        change_treasury(-deben);
        this_year.expenses.disasters += deben;
        break;

    case efinance_request_import:
        change_treasury(-deben);
        this_year.expenses.imports += deben;
        break;

    case efinance_request_export:
        change_treasury(deben);
        this_year.income.exports += deben;
        break;

    case efinance_request_personal_salary:
        salary_so_far += deben;
        city_kingdome().personal_savings += deben;
        change_treasury(-deben);
        break;

    case efinance_request_gold_delivered:
        change_treasury(deben);
        this_year.income.gold_delivered += deben;
        break;

    case efinance_request_tax_collected:
        this_year.income.taxes += deben;
        change_treasury(deben);
        break;

    case efinance_request_construction:
        change_treasury(-deben);
        this_year.expenses.construction += deben;
        break;

    default:
        verify_no_crash(false && "something strange");
    }
}

void city_finance_t::donate(int amount) {
    change_treasury(amount);
    this_year.income.donated += amount;
}

void city_finance_t::cheat_add_money(int amount) {
    change_treasury(amount);
    cheated_money += amount;
}

void city_finance_t::pay_monthly_wages() {
    int monthly_wages = wages * city_labor().workers_employed / 10 / 12;
    int treasury_pay = monthly_wages;
    int grain_deben_paid = 0;

    if (!!game_features::gameplay_enhanced_historical_economy && monthly_wages > 0) {
        const int grain_budget = monthly_wages / 2;
        int price = trade_prices().buy(RESOURCE_GRAIN);
        if (price < 1) {
            price = 1;
        }
        const int want_units = grain_budget / price;
        if (want_units > 0) {
            event_granaries_remove_resource ev{RESOURCE_GRAIN, want_units};
            city_resource().granaries_remove_resource(ev);
            const int removed = want_units - ev.amount;
            if (removed > 0) {
                grain_deben_paid = removed * price;
                if (grain_deben_paid > monthly_wages) {
                    grain_deben_paid = monthly_wages;
                }
                treasury_pay = monthly_wages - grain_deben_paid;
            }
        }
    }

    change_treasury(-treasury_pay);
    wages_so_far += monthly_wages;
    wages_grain_deben_so_far += grain_deben_paid;
    wage_rate_paid_this_year += wages;
}

int city_finance_t::interest_rate() const {
    const int rate = scenario().debt_interest();
    if (!city_temple_complexes().id(BUILDING_TEMPLE_COMPLEX_RA)) {
        return rate;
    }
    return std::max(0, rate - finance_rules.ra_complex_interest_reduction);
}

void city_finance_t::pay_monthly_interest() {
    if (_treasury < 0) {
        int interest = calc_adjust_with_percentage(-_treasury, interest_rate()) / 12;
        change_treasury(-interest);
        interest_so_far += interest;
    }
}

void city_finance_t::pay_monthly_salary() {
    if (is_out_of_money()) {
        return;
    }

    if (!building_mansion::exist_in_city()) {
        return;
    }

    int salary = city_kingdome().salary_amount;
    apply(efinance_request_personal_salary, salary);

    building_mansion::update_money_values();
}

void city_finance_t::advance_month() {
    crimes_this_month = 0;
    gold_stolen_this_month = 0;
    pay_monthly_wages();
    pay_monthly_interest();
    pay_monthly_salary();
    city_kingdome().update_debt_months();
}

void city_finance_t::copy_amounts_to_last_year() {
    // wages
    last_year.expenses.wages = wages_so_far;
    wages_so_far = 0;
    wages_grain_deben_last_year = wages_grain_deben_so_far;
    wages_grain_deben_so_far = 0;
    wage_rate_paid_last_year = wage_rate_paid_this_year;
    wage_rate_paid_this_year = 0;

    // import/export
    last_year.income.exports = this_year.income.exports;
    this_year.income.exports = 0;
    last_year.expenses.imports = this_year.expenses.imports;
    this_year.expenses.imports = 0;

    // construction
    last_year.expenses.construction = this_year.expenses.construction;
    this_year.expenses.construction = 0;

    // interest
    last_year.expenses.interest = interest_so_far;
    interest_so_far = 0;

    // salary
    last_year.expenses.salary = salary_so_far;
    salary_so_far = 0;

    // sundries
    last_year.expenses.festivals = this_year.expenses.festivals;
    this_year.expenses.festivals = 0;
    last_year.expenses.disasters = this_year.expenses.disasters;
    this_year.expenses.disasters = 0;
    last_year.expenses.kingdome = this_year.expenses.kingdome;
    this_year.expenses.kingdome = 0;
    last_year.expenses.stolen = this_year.expenses.stolen;
    this_year.expenses.stolen = 0;

    // donations
    last_year.income.donated = this_year.income.donated;
    this_year.income.donated = 0;

    last_year.income.gold_delivered = this_year.income.gold_delivered;
    this_year.income.gold_delivered = 0;
}

void city_finance_t::pay_tribute() {
    const int population = city_population().current;
    int income
      = last_year.income.donated + last_year.income.taxes + last_year.income.exports + last_year.income.gold_delivered;
    int expenses = last_year.expenses.salary + last_year.expenses.interest + last_year.expenses.construction
                   + last_year.expenses.wages + last_year.expenses.imports;

    tribute_not_paid_last_year = 0;
    if (city_kingdome().player_rank == PLAYER_RANK_PHARAOH) {
        tribute_not_paid_total_years = 0;
        last_year.expenses.tribute = 0;
    } else if (_treasury <= 0) {
        // city is in debt
        tribute_not_paid_last_year = 1;
        tribute_not_paid_total_years++;
        last_year.expenses.tribute = 0;
    } else if (income <= expenses) {
        // city made a loss: fixed tribute based on population
        tribute_not_paid_total_years = 0;
        if (population > 2000)
            last_year.expenses.tribute = 200;
        else if (population > 1000)
            last_year.expenses.tribute = 100;
        else {
            last_year.expenses.tribute = 0;
        }
    } else {
        // city made a profit: tribute is max of: 25% of profit, fixed tribute based
        // on population
        tribute_not_paid_total_years = 0;
        if (population > 5000)
            last_year.expenses.tribute = 500;
        else if (population > 3000)
            last_year.expenses.tribute = 400;
        else if (population > 2000)
            last_year.expenses.tribute = 300;
        else if (population > 1000)
            last_year.expenses.tribute = 225;
        else if (population > 500)
            last_year.expenses.tribute = 150;
        else {
            last_year.expenses.tribute = 50;
        }
        int pct_profit = calc_adjust_with_percentage(income - expenses, 25);
        if (pct_profit > last_year.expenses.tribute)
            last_year.expenses.tribute = pct_profit;
    }

    change_treasury(-last_year.expenses.tribute);
    this_year.expenses.tribute = 0;

    last_year.balance = _treasury;
    last_year.income.total = income;
    last_year.expenses.total = last_year.expenses.tribute + expenses;
}

void city_finance_t::advance_year() {
    copy_amounts_to_last_year();
    pay_tribute();
}

void city_finance_t::change_treasury(int delta) {
    _treasury += delta;
    events::emit(event_finance_changed{_treasury});
}

void city_finance_t::init_funds(int amount) {
    _treasury = amount;
    last_year.balance = amount;
    events::emit(event_finance_changed{_treasury});
}

city_finance_t& city_finance() {
    return xvalue<city_finance_t>::ref();
}

void city_finance_t::reset() {
    *this = {};
}

class finance_sim_system : public sim_system {
public:
    const char* name() const override { return "finance"; }
    void on_reset() override {
        city_finance().reset();
        city_finance().init();
    }
    void push_save_sections() override { g_chunk_io.push_chunk<city_finance_chunk>(city_finance_chunk::size, false); }
    void register_steps(sim_schedule_t& schedule) override {
        schedule.add({sim_step_finance_month, SIM_PHASE_MONTH_CITY, [](int) { city_finance().advance_month(); }});
        schedule.add({sim_step_finance_year, SIM_PHASE_YEAR, [](int) { city_finance().advance_year(); }});
    }
};

void ANK_REGISTER_APPLICATION_MODULE(register_finance_system) {
    static finance_sim_system system;
    g_simulation.register_system(&system);
}
