#include "city/city_finance_chunks.h"
#include "city/city_taxes.h"

#include "city/city_finance.h"
#include "io/io_buffer.h"

#include <cstdint>

namespace {
    template <int V>
    struct city_finance_layout;

    template <>
    struct city_finance_layout<203> {
        static constexpr int size = 137;

        int8_t tax_percentage;
        int32_t treasury;
        int8_t wages;
        int8_t wages_kingdome;
        int32_t taxes_this_year;
        int32_t taxes_last_year;
        uint16_t exports_this_year;
        uint16_t exports_last_year;
        uint16_t imports_this_year;
        uint16_t imports_last_year;
        int16_t interest_so_far;
        uint16_t interest_last_year;
        uint16_t interest_this_year;
        uint16_t stolen_last_year;
        uint16_t stolen_this_year;
        uint16_t construction_last_year;
        uint16_t construction_this_year;
        uint16_t salary_last_year;
        uint16_t salary_this_year;
        uint16_t salary_so_far;
        int32_t income_last_year;
        int32_t income_this_year;
        int32_t expenses_last_year;
        int32_t expenses_this_year;
        int32_t net_in_out_last_year;
        int32_t net_in_out_this_year;
        int32_t balance_last_year;
        int32_t balance_this_year;
        int32_t cheated_money;
        uint16_t festivals_last_year;
        uint16_t festivals_this_year;
        uint16_t kingdome_last_year;
        uint16_t kingdome_this_year;
        uint16_t tribute_this_year;
        uint16_t tribute_last_year;
        int32_t wages_so_far;
        uint16_t wages_this_year;
        uint16_t wages_last_year;
        uint16_t gold_this_year;
        uint16_t gold_last_year;
        uint16_t disasters_this_year;
        uint16_t disasters_last_year;
        int32_t donated_last_year;
        int32_t donated_this_year;
        int32_t wage_rate_paid_this_year;
        uint8_t tribute_not_paid_last_year;
        uint8_t tribute_not_paid_total_years;
        int32_t wage_rate_paid_last_year;
        int32_t crimes_this_month;
        int32_t gold_stolen_this_month;

        void load(io_buffer* iob) {
            iob->bind_i8(tax_percentage);
            iob->bind_i32(treasury);
            iob->bind_i8(wages);
            iob->bind_i8(wages_kingdome);
            iob->bind_i32(taxes_this_year);
            iob->bind_i32(taxes_last_year);
            iob->bind_u16(exports_this_year);
            iob->bind_u16(exports_last_year);
            iob->bind_u16(imports_this_year);
            iob->bind_u16(imports_last_year);
            iob->bind_i16(interest_so_far);
            iob->bind_u16(interest_last_year);
            iob->bind_u16(interest_this_year);
            iob->bind_u16(stolen_last_year);
            iob->bind_u16(stolen_this_year);
            iob->bind_u16(construction_last_year);
            iob->bind_u16(construction_this_year);
            iob->bind_u16(salary_last_year);
            iob->bind_u16(salary_this_year);
            iob->bind_u16(salary_so_far);
            iob->bind_i32(income_last_year);
            iob->bind_i32(income_this_year);
            iob->bind_i32(expenses_last_year);
            iob->bind_i32(expenses_this_year);
            iob->bind_i32(net_in_out_last_year);
            iob->bind_i32(net_in_out_this_year);
            iob->bind_i32(balance_last_year);
            iob->bind_i32(balance_this_year);
            iob->bind_i32(cheated_money);
            iob->bind_u16(festivals_last_year);
            iob->bind_u16(festivals_this_year);
            iob->bind_u16(kingdome_last_year);
            iob->bind_u16(kingdome_this_year);
            iob->bind_u16(tribute_this_year);
            iob->bind_u16(tribute_last_year);
            iob->bind_i32(wages_so_far);
            iob->bind_u16(wages_this_year);
            iob->bind_u16(wages_last_year);
            iob->bind_u16(gold_this_year);
            iob->bind_u16(gold_last_year);
            iob->bind_u16(disasters_this_year);
            iob->bind_u16(disasters_last_year);
            iob->bind_i32(donated_last_year);
            iob->bind_i32(donated_this_year);
            iob->bind_i32(wage_rate_paid_this_year);
            iob->bind_u8(tribute_not_paid_last_year);
            iob->bind_u8(tribute_not_paid_total_years);
            iob->bind_i32(wage_rate_paid_last_year);
            iob->bind____skip(4);
            iob->bind_i32(crimes_this_month);
            iob->bind_i32(gold_stolen_this_month);
            verify_no_crash(iob->get_offset() == size);
        }

        void upgrade() const {
            auto& finance = city_finance();
            city_taxes().tax_percentage = tax_percentage;
            finance.restore_treasury(treasury);
            finance.wages = wages;
            finance.wages_kingdome = wages_kingdome;
            finance.this_year.income.taxes = taxes_this_year;
            finance.last_year.income.taxes = taxes_last_year;
            finance.this_year.income.exports = exports_this_year;
            finance.last_year.income.exports = exports_last_year;
            finance.this_year.expenses.imports = imports_this_year;
            finance.last_year.expenses.imports = imports_last_year;
            finance.interest_so_far = interest_so_far;
            finance.last_year.expenses.interest = interest_last_year;
            finance.this_year.expenses.interest = interest_this_year;
            finance.last_year.expenses.stolen = stolen_last_year;
            finance.this_year.expenses.stolen = stolen_this_year;
            finance.last_year.expenses.construction = construction_last_year;
            finance.this_year.expenses.construction = construction_this_year;
            finance.last_year.expenses.salary = salary_last_year;
            finance.this_year.expenses.salary = salary_so_far;
            finance.salary_so_far = salary_so_far;
            finance.last_year.income.total = income_last_year;
            finance.this_year.income.total = income_this_year;
            finance.last_year.expenses.total = expenses_last_year;
            finance.this_year.expenses.total = expenses_this_year;
            finance.last_year.net_in_out = net_in_out_last_year;
            finance.this_year.net_in_out = net_in_out_this_year;
            finance.last_year.balance = balance_last_year;
            finance.this_year.balance = balance_this_year;
            finance.cheated_money = cheated_money;
            finance.last_year.expenses.requests_and_festivals
              = festivals_last_year + kingdome_last_year + disasters_last_year;
            finance.this_year.expenses.requests_and_festivals
              = festivals_this_year + kingdome_this_year + disasters_this_year;
            finance.this_year.expenses.tribute = tribute_this_year;
            finance.last_year.expenses.tribute = tribute_last_year;
            finance.wages_so_far = wages_so_far;
            finance.this_year.expenses.wages = wages_this_year;
            finance.last_year.expenses.wages = wages_last_year;
            finance.this_year.income.gold_delivered = gold_this_year;
            finance.last_year.income.gold_delivered = gold_last_year;
            finance.last_year.income.donated = donated_last_year;
            finance.this_year.income.donated = donated_this_year;
            finance.wage_rate_paid_this_year = wage_rate_paid_this_year;
            finance.tribute_not_paid_last_year = tribute_not_paid_last_year != 0;
            finance.tribute_not_paid_total_years = tribute_not_paid_total_years;
            finance.wage_rate_paid_last_year = wage_rate_paid_last_year;
            finance.crimes_this_month = crimes_this_month;
            finance.gold_stolen_this_month = gold_stolen_this_month;
            finance.wages_grain_deben_so_far = 0;
            finance.wages_grain_deben_last_year = 0;
        }
    };

    template <>
    struct city_finance_layout<204> {
        static constexpr int size = 197;

        int8_t tax_percentage;
        int32_t treasury;
        int8_t wages;
        int8_t wages_kingdome;
        int32_t taxes_this_year;
        int32_t taxes_last_year;
        int32_t exports_this_year;
        int32_t exports_last_year;
        int32_t imports_this_year;
        int32_t imports_last_year;
        int32_t interest_so_far;
        int32_t interest_last_year;
        int32_t interest_this_year;
        int32_t stolen_last_year;
        int32_t stolen_this_year;
        int32_t construction_last_year;
        int32_t construction_this_year;
        int32_t salary_last_year;
        int32_t salary_this_year;
        int32_t salary_so_far;
        int32_t income_last_year;
        int32_t income_this_year;
        int32_t expenses_last_year;
        int32_t expenses_this_year;
        int32_t net_in_out_last_year;
        int32_t net_in_out_this_year;
        int32_t balance_last_year;
        int32_t balance_this_year;
        int32_t cheated_money;
        int32_t festivals_last_year;
        int32_t festivals_this_year;
        int32_t kingdome_last_year;
        int32_t kingdome_this_year;
        int32_t tribute_this_year;
        int32_t tribute_last_year;
        int32_t wages_so_far;
        int32_t wages_this_year;
        int32_t wages_last_year;
        int32_t gold_this_year;
        int32_t gold_last_year;
        int32_t disasters_this_year;
        int32_t disasters_last_year;
        int32_t donated_last_year;
        int32_t donated_this_year;
        int32_t wage_rate_paid_this_year;
        uint8_t tribute_not_paid_last_year;
        uint8_t tribute_not_paid_total_years;
        int32_t wage_rate_paid_last_year;
        int32_t crimes_this_month;
        int32_t gold_stolen_this_month;
        int32_t wages_grain_deben_so_far;
        int32_t wages_grain_deben_last_year;

        void load(io_buffer* iob) {
            iob->bind_i8(tax_percentage);
            iob->bind_i32(treasury);
            iob->bind_i8(wages);
            iob->bind_i8(wages_kingdome);
            iob->bind_i32(taxes_this_year);
            iob->bind_i32(taxes_last_year);
            iob->bind_i32(exports_this_year);
            iob->bind_i32(exports_last_year);
            iob->bind_i32(imports_this_year);
            iob->bind_i32(imports_last_year);
            iob->bind_i32(interest_so_far);
            iob->bind_i32(interest_last_year);
            iob->bind_i32(interest_this_year);
            iob->bind_i32(stolen_last_year);
            iob->bind_i32(stolen_this_year);
            iob->bind_i32(construction_last_year);
            iob->bind_i32(construction_this_year);
            iob->bind_i32(salary_last_year);
            iob->bind_i32(salary_this_year);
            iob->bind_i32(salary_so_far);
            iob->bind_i32(income_last_year);
            iob->bind_i32(income_this_year);
            iob->bind_i32(expenses_last_year);
            iob->bind_i32(expenses_this_year);
            iob->bind_i32(net_in_out_last_year);
            iob->bind_i32(net_in_out_this_year);
            iob->bind_i32(balance_last_year);
            iob->bind_i32(balance_this_year);
            iob->bind_i32(cheated_money);
            iob->bind_i32(festivals_last_year);
            iob->bind_i32(festivals_this_year);
            iob->bind_i32(kingdome_last_year);
            iob->bind_i32(kingdome_this_year);
            iob->bind_i32(tribute_this_year);
            iob->bind_i32(tribute_last_year);
            iob->bind_i32(wages_so_far);
            iob->bind_i32(wages_this_year);
            iob->bind_i32(wages_last_year);
            iob->bind_i32(gold_this_year);
            iob->bind_i32(gold_last_year);
            iob->bind_i32(disasters_this_year);
            iob->bind_i32(disasters_last_year);
            iob->bind_i32(donated_last_year);
            iob->bind_i32(donated_this_year);
            iob->bind_i32(wage_rate_paid_this_year);
            iob->bind_u8(tribute_not_paid_last_year);
            iob->bind_u8(tribute_not_paid_total_years);
            iob->bind_i32(wage_rate_paid_last_year);
            iob->bind____skip(4);
            iob->bind_i32(crimes_this_month);
            iob->bind_i32(gold_stolen_this_month);
            iob->bind_i32(wages_grain_deben_so_far);
            iob->bind_i32(wages_grain_deben_last_year);
            verify_no_crash(iob->get_offset() == size);
        }

        void upgrade() const {
            auto& finance = city_finance();
            city_taxes().tax_percentage = tax_percentage;
            finance.restore_treasury(treasury);
            finance.wages = wages;
            finance.wages_kingdome = wages_kingdome;
            finance.this_year.income.taxes = taxes_this_year;
            finance.last_year.income.taxes = taxes_last_year;
            finance.this_year.income.exports = exports_this_year;
            finance.last_year.income.exports = exports_last_year;
            finance.this_year.expenses.imports = imports_this_year;
            finance.last_year.expenses.imports = imports_last_year;
            finance.interest_so_far = interest_so_far;
            finance.last_year.expenses.interest = interest_last_year;
            finance.this_year.expenses.interest = interest_this_year;
            finance.last_year.expenses.stolen = stolen_last_year;
            finance.this_year.expenses.stolen = stolen_this_year;
            finance.last_year.expenses.construction = construction_last_year;
            finance.this_year.expenses.construction = construction_this_year;
            finance.last_year.expenses.salary = salary_last_year;
            finance.this_year.expenses.salary = salary_this_year;
            finance.salary_so_far = salary_so_far;
            finance.last_year.income.total = income_last_year;
            finance.this_year.income.total = income_this_year;
            finance.last_year.expenses.total = expenses_last_year;
            finance.this_year.expenses.total = expenses_this_year;
            finance.last_year.net_in_out = net_in_out_last_year;
            finance.this_year.net_in_out = net_in_out_this_year;
            finance.last_year.balance = balance_last_year;
            finance.this_year.balance = balance_this_year;
            finance.cheated_money = cheated_money;
            finance.last_year.expenses.requests_and_festivals
              = festivals_last_year + kingdome_last_year + disasters_last_year;
            finance.this_year.expenses.requests_and_festivals
              = festivals_this_year + kingdome_this_year + disasters_this_year;
            finance.this_year.expenses.tribute = tribute_this_year;
            finance.last_year.expenses.tribute = tribute_last_year;
            finance.wages_so_far = wages_so_far;
            finance.this_year.expenses.wages = wages_this_year;
            finance.last_year.expenses.wages = wages_last_year;
            finance.this_year.income.gold_delivered = gold_this_year;
            finance.last_year.income.gold_delivered = gold_last_year;
            finance.last_year.income.donated = donated_last_year;
            finance.this_year.income.donated = donated_this_year;
            finance.wage_rate_paid_this_year = wage_rate_paid_this_year;
            finance.tribute_not_paid_last_year = tribute_not_paid_last_year != 0;
            finance.tribute_not_paid_total_years = tribute_not_paid_total_years;
            finance.wage_rate_paid_last_year = wage_rate_paid_last_year;
            finance.crimes_this_month = crimes_this_month;
            finance.gold_stolen_this_month = gold_stolen_this_month;
            finance.wages_grain_deben_so_far = wages_grain_deben_so_far;
            finance.wages_grain_deben_last_year = wages_grain_deben_last_year;
        }
    };

    template <int V>
    void load_finance_layout(io_buffer* iob) {
        city_finance_layout<V> layout{};
        layout.load(iob);
        layout.upgrade();
    }
} // namespace

void city_finance_chunk::bind_data(io_buffer* iob) {
    auto& finance = city_finance();
    iob->bind(BIND_SIGNATURE_INT8, &city_taxes().tax_percentage);
    iob->bind(BIND_SIGNATURE_INT32, &finance._treasury);
    iob->bind(BIND_SIGNATURE_INT8, &finance.wages);
    iob->bind(BIND_SIGNATURE_INT8, &finance.wages_kingdome);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.income.taxes);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.income.taxes);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.income.exports);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.income.exports);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.imports);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.imports);
    iob->bind(BIND_SIGNATURE_INT32, &finance.interest_so_far);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.interest);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.interest);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.stolen);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.stolen);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.construction);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.construction);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.salary);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.salary);
    iob->bind(BIND_SIGNATURE_INT32, &finance.salary_so_far);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.income.total);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.income.total);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.total);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.total);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.net_in_out);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.net_in_out);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.balance);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.balance);
    iob->bind(BIND_SIGNATURE_INT32, &finance.cheated_money);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.requests_and_festivals);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.requests_and_festivals);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.tribute);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.tribute);
    iob->bind(BIND_SIGNATURE_INT32, &finance.wages_so_far);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.expenses.wages);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.expenses.wages);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.income.gold_delivered);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.income.gold_delivered);
    iob->bind(BIND_SIGNATURE_INT32, &finance.last_year.income.donated);
    iob->bind(BIND_SIGNATURE_INT32, &finance.this_year.income.donated);
    iob->bind(BIND_SIGNATURE_INT32, &finance.wage_rate_paid_this_year);
    iob->bind(BIND_SIGNATURE_UINT8, &finance.tribute_not_paid_last_year);
    iob->bind(BIND_SIGNATURE_UINT8, &finance.tribute_not_paid_total_years);
    iob->bind(BIND_SIGNATURE_INT32, &finance.wage_rate_paid_last_year);
    iob->bind____skip(4);
    iob->bind(BIND_SIGNATURE_INT32, &finance.crimes_this_month);
    iob->bind(BIND_SIGNATURE_INT32, &finance.gold_stolen_this_month);
    iob->bind(BIND_SIGNATURE_INT32, &finance.wages_grain_deben_so_far);
    iob->bind(BIND_SIGNATURE_INT32, &finance.wages_grain_deben_last_year);
    verify_no_crash(iob->get_offset() == city_finance_chunk::size);
}

void city_finance_chunk::load_layout(io_buffer* iob, int file_version) {
    if (file_version < 204) {
        load_finance_layout<203>(iob);
    } else {
        load_finance_layout<204>(iob);
    }
}
