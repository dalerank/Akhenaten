require tests/integral_test

// OG house_evolve.c evolve_level: a decaying house waits HOUSE_DEVOLVE_DELAY_DAYS (2) and devolves on the
// third bad day. A missing config key used to zero can_devolve and devolve on the first day.

let DECAYING = -1

[export]
function run_test() {
    test_reload_city_session()
    let center = map_center()
    let house = test_building_create(BuildingType.house_crude_hut, center.x, center.y - 14)
    if (!check(house != 0 && test_house_change_to(house, BuildingType.house_sturdy_hut) != 0, "a sturdy hut")) {
        return
    }
    test_house_set_population(house, 5)
    check_equal(test_house_evolve_status(house), DECAYING, "the status of the hut")

    let days = fixed_array(BuildingType.house_sturdy_hut, BuildingType.house_sturdy_hut, BuildingType.house_crude_hut)
    for (want, day in days, count(1)) {
        check_equal(test_house_evolve_day(house), int(want), "the house after bad day {day}")
    }
}
