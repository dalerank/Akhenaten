require tests/integral_test

// OG building_info.c: a talker's window shows "tell me more" (lang 18/7) while another city problem weighs more
// than 1; the button moves the phrase to the next problem (window_figure_info_button_city_problem) and the advisor
// button follows the phrase's advisor.

let HEALTH_GROUP = 8
let HEALTH_PROBLEM = 0

[export]
function run_test() {
    set_feature("gameplay_change_walker_phrases_remake", false)
    test_ensure_city_session()
    test_city_problem_calm()
    let paused = game_paused()
    game_set_paused(true)

    // The work camp only gives a tile to click.
    let camp = create_building(BuildingType.work_camp)
    let juggler = create_figure(FigureType.juggler, building_tile(camp))
    test_figure_set_speed(juggler, 0)
    test_pump_frames(3)
    with_info_window(camp) {
        check_equal(object_info_figure_id(), juggler, "the figure of the window")
        set_city_problem(CRISIS_CITY)
        test_figure_set_phrase(juggler, HEALTH_GROUP, HEALTH_PROBLEM)
        test_pump_frames(3)
        check_equal(test_info_ui_enabled("tell_more"), 1, "tell me more in a crisis city")

        let before = test_info_ui_text("phrase")
        test_info_ui_event("tell_more")
        test_pump_frames(3)
        check_equal(test_figure_phrase_now(juggler), "10:7:juggler_g08.wav", "the phrase after the click")
        let after = test_info_ui_text("phrase")
        check(after != "" && after != before, "the text of the window changes: {after}")

        set_city_problem(CALM_CITY)
        test_pump_frames(3)
        check_equal(test_info_ui_enabled("tell_more"), 0, "tell me more in a calm city")
    }
    game_set_paused(paused)
}
