require tests/industry

function check_overlay(pit : int; reason : DestroyReason; dug : bool) {
    building_at(pit).destroy_reason = reason
    building_at(pit).play_animation = true
    test_building_update_graphic(pit)
    check_equal(test_building_has_overlay(pit, "clay"), dug, "the clay of the pit, {reason}")
}

[export]
function run_test() {
    start_city()
    let center = map_center()
    test_prepare_shoreline_patch(center, 6, 2)
    let pit = place_checked(BuildingType.clay_pit, center + int2(-1, -3))
    check(test_building_has_overlay(pit, "clay"), "a new pit shows clay")
    check_overlay(pit, DestroyReason.flooded, false)
    check(!building_at(pit).play_animation, "nobody works in a flooded pit")
    check_overlay(pit, DestroyReason.simple, true)
}
