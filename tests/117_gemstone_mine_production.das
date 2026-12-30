require tests/industry

[export]
function run_test() {
    start_city()
    let center = map_center()
    add_rocks(center)
    test_map_gems_init()
    let mine = place_checked(BuildingType.gemstone_mine, center)
    check_equal(building_at(mine).output_resource, Resource.gems, "the output of the mine")
    test_building_set_workers(mine, 8)
    test_building_set_houses_covered(mine, 100)
    test_building_update_day(mine)
    let before = building_industry_progress_pct(mine)
    for (_ in range(8)) {
        test_city_industry_update_production()
    }
    check(building_industry_progress_pct(mine) > before, "the mine beside the rock makes progress")
}
