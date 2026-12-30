require tests/integral_test

function check_highlight(tile : int2; mode : HighlightMode; what : string) {
    check_equal(map_is_highlighted(tile), int(mode), "{what} at {tile}")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    set_feature("gameui_walker_waypoints", true)
    let center = map_center()
    test_prepare_shoreline_patch(center, 4, 2)

    allow_building(BuildingType.water_lift)
    let lift = test_building_place(BuildingType.water_lift, center - int2(1))
    check(lift != 0, "a water lift is placed")
    test_building_update_day(lift)
    building_highlight_waypoints(lift)
    for (i in range(2)) {
        check_highlight(building_water_access_tile(lift, i), HighlightMode.green, "the tile {i} the lift takes water from")
        check_highlight(building_water_output_tile(lift, i), HighlightMode.yellow, "the tile {i} the lift gives water to")
    }

    test_reload_city_session()
    let dock = test_shoreline_building_place(BuildingType.dock, 3)
    check(dock != 0, "a dock is placed")
    test_building_call(dock, "update_month")
    building_highlight_waypoints(dock)
    for (i in range(2)) {
        let tile = building_water_access_tile(dock, i)
        check(tile.x >= 0, "the dock has the water tile {i}")
        check_highlight(tile, HighlightMode.green, "the water tile {i} of the dock")
    }
}
