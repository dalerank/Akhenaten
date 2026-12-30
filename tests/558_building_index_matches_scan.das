require tests/integral_test

function check_index(when : string) {
    check_equal(test_building_index_matches_scan(), "", "the index {when}")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let corner = map_center() - int2(10)
    var houses : array<int>
    for (offset in fixed_array(int2(0, 0), int2(1, 0), int2(0, 1), int2(1, 1), int2(4, 0), int2(6, 0))) {
        let house = create_building(BuildingType.house_spacious_apartment, corner + offset)
        test_house_set_population(house, 8)
        houses.push(house)
    }
    check_index("of the placed houses")

    test_house_change_to(houses[4], BuildingType.house_sturdy_hut)
    test_house_change_to(houses[5], BuildingType.house_elegant_manor)
    check_equal(test_house_expand(houses[0]), int(BuildingType.house_common_residence), "the four houses become one")
    check_index("after the houses change")

    test_building_destroy_by_enemy(houses[4])
    test_run_ticks(200)
    check_index("after a house is destroyed")
    save_and_load("558")
    check_index("after the load")
}
