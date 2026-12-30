require tests/land

let FARM = BuildingType.grain_meadow_farm

[export]
function run_test() {
    start_city()
    check_equal(test_building_place(FARM, map_center() - int2(1)), 0, "a meadow farm on clear land")
    place_farm(FARM, map_center(), TERRAIN_MEADOW)
}
