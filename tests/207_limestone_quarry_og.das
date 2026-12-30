require tests/industry

let QUARRY = BuildingType.limestone_quarry
let NEARBY_HOUSES = "gameplay_change_industry_nearby_houses"

function progress_after_day(quarry, houses : int) : int {
    test_building_set_houses_covered(quarry, houses)
    test_city_industry_update_production()
    return building_industry_progress(quarry)
}

[export]
function run_test() {
    set_feature("gameplay_change_industry_remake_rates", false)
    set_feature(NEARBY_HOUSES, false)
    start_city()
    let site = map_center()
    add_rocks(site, TERRAIN_ROCK | TERRAIN_ORE)
    check_not_equal(test_placement(QUARRY, site), CAN_PLACE, "limestone beside ore")
    check_equal(test_placement(BuildingType.stone_quarry, site), CAN_PLACE, "a stone quarry beside ore")
    for (tile in tile_box(site + int2(2, 0), site + int2(2, 1))) {
        map_terrain_remove(tile, TERRAIN_ORE)
    }
    test_map_quarry_deposits_init()
    check_equal(test_placement(QUARRY, site), CAN_PLACE, "limestone beside plain rock")

    let quarry = place_checked(QUARRY, site)
    test_building_set_workers(quarry, 8)
    test_building_update_day(quarry)
    check_equal(building_industry_progress(quarry), 0, "progress before the first day")
    check_equal(progress_after_day(quarry, 0), 0, "progress without houses")
    check_equal(progress_after_day(quarry, 100), 8, "progress with houses")

    set_feature(NEARBY_HOUSES, true)
    test_building_set_houses_covered(quarry, 0)
    create_house(BuildingType.house_crude_hut, site + int2(3), 5)
    test_city_industry_update_nearby_houses_weekly()
    check(building_at(quarry).houses_covered >= 1, "the weekly scan finds the hut")
}
