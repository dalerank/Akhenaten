require tests/integral_test

let BUILD_MENU = "build_menu_widget"

function ticks_of_frames() : int {
    let before = game_simtime_absolute_tick(true)
    test_pump_frames(10)
    return game_simtime_absolute_tick(true) - before
}

[export]
function run_test() {
    test_ensure_city_session()
    game_set_paused(false)
    ui_window_city_show()
    test_pump_frames(3)
    check(ticks_of_frames() > 0, "the time runs in the city")

    show_advisor(Advisor.labor)
    check_equal(ticks_of_frames(), 0, "the ticks under the advisor of labor")

    ui_window_city_show()
    test_pump_frames(2)
    window_show_by_id(BUILD_MENU)
    test_pump_frames(2)
    check(ui_window_is(BUILD_MENU), "the build menu is open")
    check(ticks_of_frames() > 0, "the time runs under the build menu")

    window_go_back()
    test_pump_frames(2)
    check(ticks_of_frames() > 0, "the time runs in the city after the build menu")
}
