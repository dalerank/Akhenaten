require tests/integral_test

// The finance advisor's "uncollected this year" (OG yearly_uncollected_plebs + nobles) grows only from houses
// without tax coverage, and with the tax rate.

function month_uncollected(house, coverage, tax_percentage : int) : int {
    set_building_property(house, "tax_coverage", coverage)
    set_city_taxes_tax_percentage(tax_percentage)
    let before = city_taxes_yearly_uncollected()
    city_finance_collect_monthly_taxes()
    return city_taxes_yearly_uncollected() - before
}

[export]
function run_test() {
    test_reload_city_session()
    test_pump_frames(2)
    let house = create_building(BuildingType.house_crude_hut)
    check(test_house_set_population(house, 100) >= 1, "people live in the house")
    check(city_taxes_yearly_uncollected() >= 0, "the yearly sum is not negative")

    let low = month_uncollected(house, 0, 10)
    check(low > 0, "a house without coverage adds {low}")
    check_equal(month_uncollected(house, 50, 10), 0, "a covered house adds")
    let high = month_uncollected(house, 0, 20)
    check(high > low, "20% adds {high}, 10% adds {low}")
}
