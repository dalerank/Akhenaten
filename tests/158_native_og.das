require tests/integral_test

let NATIVE = FigureType.indigenous_native
let GOING_TO_MEETING = 8
let CREATED = 10

function check_meeting(native : int) {
    check_equal(test_figure_get_action(native), CREATED, "the action of a new native")
    for (_ in range(20)) {
        if (test_figure_get_action(native) != GOING_TO_MEETING) {
            test_figure_action_perform(native)
        }
    }
    check_equal(test_figure_get_action(native), GOING_TO_MEETING, "the action after the wait")
}

[export]
function run_test() {
    check_equal(test_figure_type_max_roam(NATIVE), 800, "the walk of natives")
    check_equal(test_figure_type_category(NATIVE), int(FigureCategory.native), "the category of natives")
    test_reload_city_session()
    city_remove_figures(int(NATIVE))
    let center = map_center()
    let meeting = create_building(BuildingType.unused_native_meeting_89, center + int2(6, 0))
    let hut = create_building(BuildingType.unused_native_hut_88, center)
    test_building_set_native_meeting(hut, meeting)
    building_at(hut).figure_spawn_delay = 4
    test_buildings_generate_figures()
    let natives <- figures_of(NATIVE)
    if (check_equal(length(natives), 1, "natives after 5 days")) {
        check_meeting(natives[0])
    }

    city_remove_figures(int(NATIVE))
    let drowning = create_figure(NATIVE, center + int2(2))
    let tile = figure_get_tile(drowning)
    test_make_floodplain_water(tile.x, tile.y)
    test_figure_action_perform(drowning)
    check(!is_alive(drowning), "a native drowns in the flood")

    city_remove_figures(int(NATIVE))
    let stranger = create_figure(NATIVE, center)
    test_figure_set_home(stranger, hut)
    test_figure_action_perform(stranger)
    check(!is_alive(stranger), "a native the hut does not know is gone")
}
