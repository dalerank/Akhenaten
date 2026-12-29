require tests/integral_test

// A mine that collapses costs nothing in OG and 250 with gameplay_change_random_mine_or_pit_collapses_take_money.

function collapse_cost(kind : BuildingType; takes_money : bool) : int {
    set_feature("gameplay_change_random_mine_or_pit_collapses_take_money", takes_money)
    let mine = create_building(kind)
    test_run_ticks(1)
    let treasury = city_finance_treasury()
    test_building_destroy_by_enemy(mine)
    test_run_ticks(1)
    return treasury - city_finance_treasury()
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    check_equal(collapse_cost(BuildingType.copper_mine, false), 0, "a copper mine in OG")
    check_equal(collapse_cost(BuildingType.copper_mine, true), 250, "a copper mine with the feature")
    check_equal(collapse_cost(BuildingType.gemstone_mine, true), 250, "a gemstone mine with the feature")
}
