require tests/integral_test

// OG house tax_bonus: the model tax times house_tax_bonus_percentage (110) when the flag is set.

function collected_tax() : int {
    let treasury = city_finance_treasury()
    city_finance_collect_monthly_taxes()
    return city_finance_treasury() - treasury
}

[export]
function run_test() {
    set_feature("gameplay_change_new_tax_collection_system", false)
    test_ensure_city_session()

    let house = create_building(BuildingType.house_crude_hut)
    check(test_house_set_population(house, 100) >= 1, "people live in the house")
    set_building_property(house, "tax_coverage", 50)
    set_building_property(house, "tax_bonus", 0)
    set_city_taxes_tax_percentage(10)

    let plain = collected_tax()
    check(plain > 0, "the house pays {plain} without the bonus")

    set_building_property(house, "tax_bonus", 1)
    let percentage = city_get_taxes_property_int("house_tax_bonus_percentage")
    check_equal(collected_tax(), plain * percentage / 100, "the tax with the bonus")
}
