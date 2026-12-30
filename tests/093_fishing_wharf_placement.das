require tests/integral_test

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    let center = map_center()
    for (y in range(2)) {
        for (x in range(4)) {
            map_terrain_add(center + int2(x - 2, y), TERRAIN_WATER)
        }
    }
    map_water_rebuild_shores()
    check_building_placed(test_building_place(BuildingType.fishing_wharf, center - int2(1)), BuildingType.fishing_wharf)
}
