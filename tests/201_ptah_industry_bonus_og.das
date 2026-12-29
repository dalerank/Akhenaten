require tests/integral_test

// OG Ptah industry bonus (industry_ptah_altar_bonus): with a Ptah complex and its altar a quarry adds
// num_workers / 2 to the num_workers of progress it makes per tick.

let WORKERS = 8
let ALTAR_UPGRADE = 1

function progress_after_tick(quarry : int) : int {
    test_city_industry_update_production()
    return building_industry_progress(quarry)
}

[export]
function run_test() {
    set_feature("gameplay_change_industry_remake_rates", false)
    test_reload_city_session()
    test_set_treasury(10000)

    let center = map_center()
    map_terrain_add(center + int2(2, 0), TERRAIN_ROCK)
    map_terrain_add(center + int2(2, 1), TERRAIN_ROCK)
    test_map_quarry_deposits_init()
    let quarry = test_building_place(BuildingType.stone_quarry, center)
    check_building_placed(quarry, BuildingType.stone_quarry)
    test_building_set_workers(quarry, WORKERS)
    test_building_set_houses_covered(quarry, 100)
    test_building_update_day(quarry)
    check_equal(building_industry_progress(quarry), 0, "the progress before the first tick")
    check_equal(progress_after_tick(quarry), WORKERS, "the progress without Ptah")

    let temple = test_building_place(BuildingType.temple_complex_ptah)
    check_building_placed(temple, BuildingType.temple_complex_ptah)
    check_equal(city_temple_complex_id(int(BuildingType.temple_complex_ptah)), temple, "the Ptah complex of the city")
    check_equal(progress_after_tick(quarry), 2 * WORKERS, "the progress with a complex without an altar")

    set_building_property(temple, "temple_complex_upgrades", ALTAR_UPGRADE)
    check_equal(progress_after_tick(quarry), 3 * WORKERS + WORKERS / 2, "the progress with the altar")
}
