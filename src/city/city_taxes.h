#pragma once

#include <cstdint>
#include <utility>
#include <vector>

#include "building/building_type.h"

#include "core/config_reflect.h"
#include "core/property_access.h"
#include "game/difficulty.h"

class building;
class building_house;

struct city_taxes_t {
    int32_t taxed_citizens;
    int32_t taxed_nobles;
    int32_t untaxed_citizens;
    int32_t untaxed_nobles;
    int8_t tax_percentage;
    int house_tax_bonus_percentage = 110;
    int8_t percentage_taxed_citizens;
    int8_t percentage_taxed_nobles;
    int8_t percentage_taxed_people;
    struct {
        int32_t collected_citizens;
        int32_t collected_nobles;
        int32_t uncollected_citizens;
        int32_t uncollected_nobles;
    } yearly;
    struct {
        int32_t collected_citizens;
        int32_t collected_nobles;
        int32_t uncollected_citizens;
        int32_t uncollected_nobles;
    } monthly;

    void reset();
    int estimated_income() const;
    void collect_monthly();
    void advance_year();
    void change_rate(int delta);
    int house_monthly_tax_units(building_house* house) const;
    int apply_tax_rate(int amount) const;
    int yearly_collected() const { return yearly.collected_citizens + yearly.collected_nobles; }
    int yearly_uncollected() const { return yearly.uncollected_citizens + yearly.uncollected_nobles; }
    int house_tax_income(int units) const;
    int house_tax_units_from_income(int tax_income) const;

private:
    using collector_units = std::vector<std::pair<building*, int>>;

    int tax_rate_scale() const;
    static void credit_collector(collector_units& collectors, building_id id, int units);
};
ANK_CONFIG_PROPERTY(city_taxes_t, tax_percentage, percentage_taxed_people, house_tax_bonus_percentage)

// tax_percentage: per difficulty, the percent of the taxed amount the city keeps (OG
// difficulty_tax_percentages); a mission may override it.
struct finance_tax_rules_t {
    int_dcy tax_percentage;
    int initial_tax_rate;
    int min_tax_rate;
    int max_tax_rate;
};
ANK_CONFIG_STRUCT(finance_tax_rules_t, tax_percentage, initial_tax_rate, min_tax_rate, max_tax_rate)
extern finance_tax_rules_t finance_tax_rules;

city_taxes_t& city_taxes();
