require tests/integral_test

// OG building_house_change_to has no delay between two evolutions. The remake's "at most once every 7 days"
// (house_up_delay) runs only with gameplay_change_house_evolve_delay.

let CAN_EVOLVE = 1

function check_evolve_day(delay : bool; tile : int2; want : BuildingType) {
    set_feature("gameplay_change_house_evolve_delay", delay)
    let hut = create_house(BuildingType.house_crude_hut, tile, 5)
    set_building_property(hut, "has_water_access", 1)
    set_building_property(hut, "water_supply", 1)
    check_equal(test_house_evolve_status(hut), CAN_EVOLVE, "the status of the crude hut, delay {delay}")
    check_equal(test_house_evolve_day(hut), int(want), "the house after one day, delay {delay}")
}

[export]
function run_test() {
    test_reload_city_session()
    let tile = map_center() - int2(0, 14)
    check_evolve_day(false, tile, BuildingType.house_sturdy_hut)
    check_evolve_day(true, tile + int2(4, 0), BuildingType.house_crude_hut)
}
