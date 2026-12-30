require tests/integral_test

let KINDS = fixed_array(BuildingType.sphinx, BuildingType.caesareum, BuildingType.pharos_lighthouse, BuildingType.mausoleum,
    BuildingType.sun_temple, BuildingType.alexandria_library, BuildingType.bandstand, BuildingType.pavillion)

function check_preview(kind : BuildingType; tile : int2) : int {
    city_planner_update(tile.x, tile.y)
    let placement = city_planner_can_be_placed()
    let red = test_planner_preview_red_tiles()
    check(placement != CAN_PLACE || red == 0, "{kind} can stand at {tile}, {red} red tiles")
    check(placement != CAN_NOT_PLACE || red > 0, "{kind} cannot stand at {tile} and has red tiles")
    return placement
}

[export]
function run_test() {
    test_reload_city_session()
    camera_rotate_north()
    test_set_treasury(50000)
    var placeable = 0
    for (kind in KINDS) {
        let free = test_find_buildable_tile(kind)
        check(test_planner_enter_build_mode(kind), "the build mode of {kind}")
        if (free.x >= 0) {
            placeable += check_preview(kind, free) == CAN_PLACE ? 1 : 0
        }
        check_preview(kind, int2(2))
        test_planner_exit_build_mode()
    }
    check(placeable > 0, "one of the buildings can stand on the map")
}
