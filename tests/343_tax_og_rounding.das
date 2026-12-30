require tests/integral_test

let RATE = 7
let SHARE = 50
let MISSION_SHARE = 80
let NOT_SET = -1

function collected() : int {
    let treasury = city_finance_treasury()
    city_finance_collect_monthly_taxes()
    return city_finance_treasury() - treasury
}

function tax_of(units, share : int) : int {
    return units * RATE / 100 * share / 100
}

function set_mission_tax(percentage, multipliers : int) {
    test_scenario_meta_tax("tax_percentage", percentage)
    test_scenario_meta_tax("house_tax_multipliers", multipliers)
}

function tax_income(house : int) : int {
    return test_building_property_int(house, "tax_income")
}

[export]
function run_test() {
    set_feature("gameplay_change_new_tax_collection_system", false)
    test_ensure_city_session()
    let house = create_building(BuildingType.house_crude_hut)
    let people = test_house_set_population(house, 370)
    check(people > 0, "people in the house")
    set_building_properties(house, { "tax_coverage" => 50, "tax_bonus" => 0 })
    set_city_taxes_tax_percentage(RATE)
    set_mission_tax(NOT_SET, NOT_SET)

    let level = difficulty_level()
    for (difficulty in range(5)) {
        set_difficulty(difficulty)
        let units = test_house_tax_units(house)
        check(units > 0, "the tax units at difficulty {difficulty}")
        check_equal(units, people * test_house_model_value(house, "tax_multiplier"), "the units at difficulty {difficulty}")
        check_equal(collected(), tax_of(units, SHARE), "the taxes at difficulty {difficulty}")
    }
    set_difficulty(level)

    let units = test_house_tax_units(house)
    set_mission_tax(MISSION_SHARE, NOT_SET)
    check_equal(collected(), tax_of(units, MISSION_SHARE), "the taxes with the percentage of the mission")
    set_mission_tax(NOT_SET, 300)
    check_equal(test_house_tax_units(house), units, "the tax units with the old key of the mission")
    check_equal(collected(), tax_of(units, SHARE), "the taxes with the old key of the mission")
    set_mission_tax(NOT_SET, NOT_SET)

    set_building_property(house, "tax_income", 0)
    city_finance_collect_monthly_taxes()
    check_equal(tax_income(house), SHARE * RATE * units, "the tax of the house")
    let income = SHARE * RATE * units + 123
    set_building_property(house, "tax_income", income)
    save_and_load("test_tax_income.svx")
    check_equal(tax_income(house), income, "the tax of the house after loading")
}
