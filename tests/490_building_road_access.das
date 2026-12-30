require tests/industry

function check_road_views(kind : BuildingType; hover, ghost, assumes_occupied : int) {
    check_equal(test_building_type_hover_road_access(kind), hover, "road access under the cursor, {kind}")
    check_equal(test_building_type_ghost_road_access(kind), ghost, "road access of the ghost, {kind}")
    check_equal(test_building_type_ghost_assume_occupied(kind), assumes_occupied, "the ghost takes its tiles, {kind}")
}

function check_connected(id : int) {
    test_check_kingdome_access()
    check(building_at(id).has_road_access, "the building {id} has road access")
    check_equal(test_building_road_access_match_preview(id), 1, "the road access of {id} is the previewed one")
}

[export]
function run_test() {
    check_road_views(BuildingType.firehouse, 1, 1, 0)
    check_road_views(BuildingType.booth, 1, 1, 1)
    check_road_views(BuildingType.juggler_school, 1, 1, 0)
    for (kind in fixed_array(BuildingType.house_crude_hut, BuildingType.granary, BuildingType.plaza)) {
        check_equal(test_building_type_hover_road_access(kind), 0, "road access under the cursor, {kind}")
    }

    start_city()
    let center = map_center()
    let firehouse = create_building(BuildingType.firehouse, center)
    test_building_road_access_set_stale(firehouse)
    check_equal(test_building_road_access_fields_cleared(firehouse), 0, "a stale road is known")
    test_check_kingdome_access()
    check_equal(test_building_road_access_fields_cleared(firehouse), 1, "the stale road is forgotten")

    for (offset in fixed_array(int2(1, 0), int2(2, 0), int2(1, 1))) {
        map_terrain_add(center + offset, TERRAIN_ROAD)
    }
    test_update_road_network()
    check_connected(firehouse)
    check(test_building_road_access_tile(firehouse) >= 0, "the road tile of the firehouse")

    let crossing = center + int2(10, -14)
    paint_roads(crossing, fixed_array(" # ", "###", " # "))
    test_update_road_network()
    check_connected(place_checked(BuildingType.booth, crossing))
    set_feature("gameui_show_building_road_access", true)
}
