require tests/integral_test

// OG house_evolve.c evolve_rules: a modest apartment merges with the three same-level 1x1 houses of its 2x2 block
// before it evolves (merge = 1), like every level from the crude hut to the spacious apartment.

let APARTMENT = BuildingType.house_modest_apartment

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    set_feature("gameplay_change_all_houses_merge", true)

    let tile = map_center() - int2(6)
    var houses : int[4]
    for (house, offset in houses, fixed_array(int2(0, 0), int2(1, 0), int2(0, 1), int2(1, 1))) {
        house = create_building(APARTMENT, tile + offset)
        test_house_set_population(house, 10)
    }
    test_house_evolve_day(houses[0])

    check_equal(test_houses_in_area(tile.x - 1, tile.y - 1, tile.x + 2, tile.y + 2),
        "{tile.x},{tile.y}:{int(APARTMENT)}:2:40:0:0;", "one 2x2 house of 40 people")
}
