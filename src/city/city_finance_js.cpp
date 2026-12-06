#include "city/city_finance.h"

#include "city/city.h"
#include "city/city_taxes.h"
#include "core/profiler.h"
#include "js/js_game.h"
#include "js/js_global_object.h"
#include "scenario/scenario.h"

void ank_global_obj_bind_field(js_State* J, js_StringNode name, city_finance_t::treasury_t* ptr) {
    J->bind_property(name, &ptr->value);
}

ANK_GLOBAL_OBJECT(city_finance(), __city_finance, treasury, wages, wages_kingdome, wages_so_far,
  wages_grain_deben_so_far, wages_grain_deben_last_year, cheated_money, tribute_not_paid_last_year,
  wage_rate_paid_this_year, wage_rate_paid_last_year);

ANK_GLOBAL_OBJECT(city_taxes(), __city_taxes, tax_percentage);

void __city_finance_pay_monthly_wages() {
    city_finance().pay_monthly_wages();
}
ANK_FUNCTION(__city_finance_pay_monthly_wages)

void __city_finance_cheat_add_money(int amount) {
    city_finance().cheat_add_money(amount);
}
ANK_FUNCTION_1(__city_finance_cheat_add_money)

int __city_finance_interest_rate() {
    return scenario().debt_interest();
}
ANK_FUNCTION(__city_finance_interest_rate)

int __city_finance_requests_and_festivals(bool this_year) {
    auto& year = this_year ? city_finance().this_year.expenses : city_finance().last_year.expenses;
    return year.requests_and_festivals();
}
ANK_FUNCTION_1(__city_finance_requests_and_festivals)

std::optional<bvariant> __city_finance_income(pcstr property, bool this_year) {
    const finance_overview year = this_year ? city_finance().this_year_view() : city_finance().last_year_view();
    return archive_helper::get(year.income, property, true);
}
ANK_FUNCTION_2(__city_finance_income)

std::optional<bvariant> __city_finance_expenses(pcstr property, bool this_year) {
    const finance_overview year = this_year ? city_finance().this_year_view() : city_finance().last_year_view();
    return archive_helper::get(year.expenses, property, true);
}
ANK_FUNCTION_2(__city_finance_expenses)

std::optional<bvariant> __city_finance_overview(pcstr property, bool this_year) {
    const finance_overview year = this_year ? city_finance().this_year_view() : city_finance().last_year_view();
    return archive_helper::get(year, property, true);
}
ANK_FUNCTION_2(__city_finance_overview)

int __city_taxes_estimated_income() {
    return city_taxes().estimated_income();
}
ANK_FUNCTION(__city_taxes_estimated_income)

int __city_taxes_yearly_uncollected() {
    return city_taxes().yearly_uncollected();
}
ANK_FUNCTION(__city_taxes_yearly_uncollected)

void __city_finance_collect_monthly_taxes() {
    city_taxes().collect_monthly();
}
ANK_FUNCTION(__city_finance_collect_monthly_taxes)

void __city_finance_calculate_totals() {
    city_finance().calculate_totals();
}
ANK_FUNCTION(__city_finance_calculate_totals)

std::optional<bvariant> __city_get_taxes_property(pcstr property) {
    return archive_helper::get(city_taxes(), property, true);
}
ANK_FUNCTION_1(__city_get_taxes_property)

bool __city_finance_is_out_of_money() {
    return city_finance().is_out_of_money();
}
ANK_FUNCTION(__city_finance_is_out_of_money)
