require tests/integral_test

let FEATURE = "gameplay_city_flotsam_enabled"
let FLOTSAM = FigureType.flotsam
let CREATED = 8
let FLOATING = 9
let KINDS = 4

function count_after_days(days : int) : int {
    for (_ in range(days)) {
        flotsam_day()
    }
    return length(figures_of(FLOTSAM))
}

function start_river() : int2 {
    let probe = create_figure(FLOTSAM)
    let tile = figure_get_tile(probe)
    city_remove_figures(int(FLOTSAM))
    test_make_deep_water(tile.x, tile.y)
    test_set_scenario_river_points(tile.x, tile.y, tile.x, tile.y)
    return tile
}

function check_floats(id : int; what : string) {
    check_equal(test_figure_get_action(id), FLOATING, "the action {what}")
    check_equal(test_figure_is_visible(id), 1, "the flotsam is seen {what}")
}

function check_wait() {
    let id = spawn_flotsam(2)
    test_figure_set_action(id, CREATED)
    test_figure_set_wait_ticks(id, 3)
    test_figure_action_perform(id)
    check_equal(test_figure_get_action(id), CREATED, "the action while the flotsam waits")
    check_equal(test_figure_is_visible(id), 0, "waiting flotsam is seen")
    test_figure_action_perform(id)
    test_figure_action_perform(id)
    check_floats(id, "after the wait")
    test_figure_set_action(id, 128)
    test_figure_action_perform(id)
    check(!is_alive(id), "flotsam with an unknown action is gone")
}

[export]
function run_test() {
    test_reload_city_session()
    city_remove_figures(int(FLOTSAM))
    set_feature(FEATURE, false)
    let entry = start_river()
    mission().flotsam_enabled = false
    check_equal(spawn_flotsam(0), 0, "flotsam in a scenario without it")
    check_equal(length(figures_of(FLOTSAM)), 0, "flotsam on the river of a scenario without it")

    mission().flotsam_enabled = true
    let id = spawn_flotsam(0)
    check(id != 0, "flotsam at the entry of the river")
    check_floats(id, "at the entry")
    check_equal(figure_get_resource(id), 0, "the kind of the flotsam")
    check_equal(figure_get_tile(id), entry, "the tile of the flotsam")
    test_figure_action_perform(id)
    let first = first_image(*figure_at(id), "walk")
    if (first > 0) {
        let frame = test_figure_main_image_id(id) - first
        check(frame >= 0 && frame <= 4, "the frame of the flotsam, {frame}")
    }

    city_remove_figures(int(FLOTSAM))
    check_equal(count_after_days(200), 0, "flotsam without the feature")
    set_feature(FEATURE, true)
    check_equal(count_after_days(400), 1, "flotsam with the feature")
    for (afloat in figures_of(FLOTSAM)) {
        let kind = figure_get_resource(afloat)
        check(kind >= 0 && kind < KINDS, "the kind of the flotsam, {kind}")
    }
    set_feature(FEATURE, false)

    city_remove_figures(int(FLOTSAM))
    let leaving = spawn_flotsam(1)
    for (_ in range(80)) {
        if (is_alive(leaving)) {
            test_figure_action_perform(leaving)
        }
    }
    check(!is_alive(leaving), "flotsam at the exit of the river is gone")
    check_wait()
    city_remove_figures(int(FLOTSAM))
}
