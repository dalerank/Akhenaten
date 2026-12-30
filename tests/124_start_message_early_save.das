require tests/integral_test

let NUBT = 0
let SHOWN_AGAIN = "mission_start_message: cleared for early save load"

function check_message_shown(what : string) {
    check(test_scenario_var_bool("start_message_shown"), "the start message is shown {what}")
}

[export]
function run_test() {
    game_load_mission(NUBT, 1)
    check_message_shown("at the start")
    check_equal(game_simtime_year(), scenario_start_year(), "the year of the start")
    check_equal(int(game_simtime_month()), 0, "the month of the start")

    save_and_load("test_124_early")
    check_log("{SHOWN_AGAIN} m=0")
    check_message_shown("after the load of the early save")

    set_game_simtime_month(3u)
    save_and_load("test_124_late")
    check_equal(int(game_simtime_month()), 3, "the month of the late save")
    check_no_log("{SHOWN_AGAIN} m=3")
    check_message_shown("after the load of the late save")
}
