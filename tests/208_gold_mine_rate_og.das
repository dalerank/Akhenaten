require tests/industry

let REDUCED = "gameplay_change_goldmine_reduced_production"

function progress_of_day(mine : int) : int {
    let before = building_industry_progress(mine)
    test_city_industry_update_production()
    return building_industry_progress(mine) - before
}

[export]
function run_test() {
    set_feature(REDUCED, false)
    start_city()
    let site = map_center()
    add_rocks(site, TERRAIN_ROCK | TERRAIN_ORE)
    test_map_golden_init()
    let mine = place_checked(BuildingType.gold_mine, site)
    test_building_set_workers(mine, STAFF)
    test_building_set_houses_covered(mine, 100)
    test_building_update_day(mine)
    check_equal(progress_of_day(mine), 12, "the progress of a day")
    set_feature(REDUCED, true)
    check_equal(progress_of_day(mine), 1, "the reduced progress of a day")
}
