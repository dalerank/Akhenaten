require tests/integral_test

// A copper mine needs ore next to it; with gameplay_copper_mine_can_build_near_mountains plain rock is enough.

function copper_mine_placement(tile : int2; near_mountains : bool) : int {
    set_feature("gameplay_copper_mine_can_build_near_mountains", near_mountains)
    return test_placement(BuildingType.copper_mine, tile)
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)

    let center = map_center()
    let rocks = fixed_array(center + int2(2, 0), center + int2(2, 1))
    for (rock in rocks) {
        map_terrain_add(rock, TERRAIN_ROCK | TERRAIN_ORE)
    }
    check_equal(copper_mine_placement(center, false), CAN_PLACE, "next to ore in OG")

    for (rock in rocks) {
        map_terrain_remove(rock, TERRAIN_ORE)
    }
    check_not_equal(copper_mine_placement(center, false), CAN_PLACE, "next to plain rock in OG")
    check_equal(copper_mine_placement(center, true), CAN_PLACE, "next to plain rock with the feature")
}
