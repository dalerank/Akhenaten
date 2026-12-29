require tests/tombs

let NO_ACTION = 4

function remove_funerals() {
    city_remove_figures(int(FigureType.funeral_walker))
}

function arrive(procession, tomb : int) {
    test_figure_set_action(procession, FUNERAL_ARRIVED)
    test_figure_action_perform(procession)
    check_equal(test_monument_funeral_done(tomb), 1, "the funeral of the tomb {tomb}")
}

function check_mastaba_funeral(tomb : int) {
    ask_for_linen(8, 8)
    check(scenario_burial_provisions_complete(), "the provisions are complete")
    let aborted = start_funeral(tomb)
    test_figure_set_action(aborted, FUNERAL_ABORT)
    test_figure_action_perform(aborted)
    check_equal(test_monument_funeral_done(tomb), 0, "the funeral of the tomb after an aborted procession")
    remove_funerals()

    arrive(start_funeral(tomb), tomb)
    check_equal(spawn_funerals(true), 0, "a second funeral")
    test_burial_provisions_force_dispatched(Resource.linen, 0)
    check_equal(test_monument_funeral_done(tomb), 1, "the funeral of the tomb without provisions")
    test_burial_provisions_force_dispatched(Resource.linen, 8)
    check_equal(spawn_funerals(true), 0, "a funeral after a second delivery")
    remove_funerals()
}

function check_unknown_action(tomb : int) {
    test_monument_set_funeral_done(tomb, 0)
    let procession = start_funeral(tomb)
    test_figure_set_action(procession, NO_ACTION)
    check_equal(spawn_funerals(true), procession, "a procession with an unknown action goes on")
    check_equal(test_figure_get_action(procession), FUNERAL_CREATED, "the action of the procession that goes on")
    test_figure_set_action(procession, FUNERAL_CREATED)
    check_equal(spawn_funerals(true), 0, "a funeral next to the first one")
    remove_funerals()
    test_monument_set_funeral_done(tomb, 1)
}

function check_save(tomb : int) {
    test_monument_set_funeral_done(tomb, 0)
    let procession = start_funeral(tomb)
    check_equal(test_monument_funeral_done(tomb), 0, "the funeral of the tomb before the save")
    check_survives_save(tomb)
    check_equal(test_monument_funeral_done(tomb), 0, "the funeral of the tomb after the load")
    check(figure_is_valid(procession), "the procession after the load")
    check_equal(test_funeral_target_tomb(procession), tomb, "the tomb of the procession after the load")
    check_equal(test_figure_get_action(procession), FUNERAL_GOING, "the action of the procession after the load")

    arrive(procession, tomb)
    check_survives_save(tomb)
    check_equal(test_monument_funeral_done(tomb), 1, "the funeral of the tomb after the second load")
    check_equal(spawn_funerals(true), 0, "a funeral after the second load")
}

[export]
function run_test() {
    start_monument_city()
    ask_for_linen(8, 0)
    check_equal(spawn_funerals(true), 0, "a funeral without provisions")
    let first = place_finished(BuildingType.small_mastaba, map_center() - int2(5, 2))
    check_equal(spawn_funerals(true), 0, "a funeral with a tomb and without provisions")
    check_mastaba_funeral(first)

    test_burial_provisions_clear()
    let second = place_finished(BuildingType.small_mastaba, map_center() + int2(8, -2))
    check(scenario_burial_provisions_complete(), "no provisions are complete provisions")
    arrive(start_funeral(second), second)
    remove_funerals()

    test_monument_set_funeral_done(first, 0)
    test_monument_set_funeral_done(second, 0)
    check(spawn_funerals(true) != 0, "a funeral for two tombs")
    check_equal(test_count_figures(FigureType.funeral_walker), 2, "the processions for two tombs")
    remove_funerals()
    test_monument_set_funeral_done(first, 1)
    test_monument_set_funeral_done(second, 1)

    let pyramid = place_finished(BuildingType.small_stepped_pyramid, map_center() - int2(12))
    start_funeral(pyramid)
    remove_funerals()
    test_monument_set_funeral_done(pyramid, 1)

    stock_yard(Resource.sandstone, 240, int2(100, 70))
    let mausoleum = place_finished(BuildingType.mausoleum, int2(70, 22))
    let procession = start_funeral(mausoleum)
    check(!tomb_has_road(mausoleum) || test_funeral_dest_is_road(procession) != 0, "the funeral takes the road at the mausoleum")
    arrive(procession, mausoleum)
    remove_funerals()
    check_unknown_action(mausoleum)
    check_save(pyramid)
}
