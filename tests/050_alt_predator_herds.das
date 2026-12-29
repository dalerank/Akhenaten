require tests/animals

// The predator of a map by its climate and its alternative predator flag, and create_herds puts it on the predator points.

function check_predator(climate : Climate; alternative : bool; want : FigureType) {
    test_set_scenario_climate(int(climate))
    set_scenario_alt_predator_type(alternative)
    check_equal(test_climate_predator_type(), int(want), "the predator of {climate}, alternative {alternative}")
}

function check_herds(climate : Climate; predator : FigureType) {
    test_set_scenario_climate(int(climate))
    set_scenario_alt_predator_type(true)
    city_remove_animals()
    test_clear_scenario_prey_points()
    test_clear_scenario_herd_points()
    let tile = find_herd_tile(predator)
    test_set_scenario_prey_point(0, tile.x, tile.y)
    test_set_scenario_herd_point(0, tile.x, tile.y)
    test_create_herds()
    check(test_count_figures(predator) > 0, "{predator} on the predator point")
}

[export]
function run_test() {
    test_reload_city_session()
    check_predator(Climate.central, true, FigureType.asp)
    check_predator(Climate.central, false, FigureType.hippo)
    check_predator(Climate.desert, true, FigureType.scorpion)
    check_predator(Climate.desert, false, FigureType.hyena)
    check_predator(Climate.northern, true, FigureType.lion)
    check_predator(Climate.northern, false, FigureType.crocodile)

    check_herds(Climate.central, FigureType.asp)
    check_herds(Climate.desert, FigureType.scorpion)
    check_herds(Climate.northern, FigureType.lion)
}
