require tests/integral_test

// Clearing land over a fort asks for a confirmation first and leaves the fort standing until the answer.

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(50000)
    allow_building(BuildingType.fort_ground)
    let fort = test_building_place(BuildingType.fort_infantry)
    check_building_placed(fort, BuildingType.fort_infantry)

    let tile = building_tile(fort)
    check(test_planner_enter_build_mode(BuildingType.clear_land), "the clear land mode")
    construct(tile, tile)
    test_process_events()
    check(test_popup_dialog_is_open(), "the player is asked to confirm")
    check_equal(building_at(tile.x, tile.y), fort, "the building on the tile before the answer")
    test_planner_exit_build_mode()
}
