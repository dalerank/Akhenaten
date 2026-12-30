require tests/land

[export]
function run_test() {
    set_feature("gameplay_change_well_radius_depends_moisture", false)
    start_city()
    let tile = map_center()
    map_terrain_add(tile, TERRAIN_GROUNDWATER)
    let well = test_building_place(BuildingType.well, tile)
    check_building_placed(well, BuildingType.well)

    let near = create_building(BuildingType.house_crude_hut, tile + int2(2, 0))
    let far = create_building(BuildingType.house_crude_hut, tile + int2(3, 0))
    for (house in fixed_array(near, far)) {
        set_building_properties(house, { "has_well_access" => 0, "has_water_access" => 0 })
    }
    test_building_call(well, "update_day")
    test_building_update_day(near)
    test_building_update_day(far)
    check(building_at(near).has_well_access >= 1, "a house in 2 tiles gets well water")
    check_equal(building_at(far).has_well_access, 0, "the well water of a house in 3 tiles")
    check_equal(building_at(near).has_water_access, 0, "the fountain water of a house at a well")
    check(map_terrain_is(tile + int2(2, 0), TERRAIN_FOUNTAIN_RANGE), "the well covers 2 tiles")
    check(!map_terrain_is(tile + int2(3, 0), TERRAIN_FOUNTAIN_RANGE), "the well does not cover 3 tiles")
}
