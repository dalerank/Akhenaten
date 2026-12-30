require tests/integral_test

let GULLS = FigureType.seagulls
let POINTS = FigureType.fishing_point

function check_unseen(gulls : int; what : string) {
    check_equal(test_figure_is_visible(gulls), 0, "seagulls are seen {what}")
    check(is_alive(gulls), "seagulls are there {what}")
}

function clear_points() {
    city_remove_figures(int(GULLS))
    city_remove_figures(int(POINTS))
}

[export]
function run_test() {
    test_reload_city_session()
    clear_points()
    let gulls = create_figure(GULLS, int2(10))
    check_unseen(gulls, "at first")
    check_equal(figure_get_tile(gulls), int2(10), "the tile of the seagulls")
    test_figure_set_visible(gulls, 1)
    test_figure_action_perform(gulls)
    check_unseen(gulls, "after a tick")

    clear_points()
    test_clear_scenario_fishing_points()
    test_set_scenario_fishing_point(0, 12, 14)
    test_set_scenario_fishing_point(1, 20, 22)
    test_fishing_points_create()
    for (kind in fixed_array(GULLS, POINTS)) {
        check_equal(length(figures_of(kind)), 2, "{kind} of two fishing points")
    }
    test_fishing_points_clear()
    for (kind in fixed_array(GULLS, POINTS)) {
        check_equal(length(figures_of(kind)), 0, "{kind} without fishing points")
    }
}
