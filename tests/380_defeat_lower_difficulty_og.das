require tests/integral_test

// OG defeat by time limit (city/kingdom.c city_victory_check, window/victory_dialog.c city_defeat_options,
// window/mission_flow.c defeat_button_easier). On Normal the time limit ends the mission without the defeat popup
// and the defeat window offers "Lower Difficulty"; it lowers the difficulty to Easy and the city goes on with
// two more years. Losing again on Easy lowers to Very Easy with seven more years; on Very Easy the popup comes
// first and the window offers only replay / new game. Hard lowers straight to Easy.

let VERY_EASY = 0
let EASY = 1
let NORMAL = 2
let HARD = 3
let WINDOW = "window_mission_lost"

enum DefeatChoice {
    new_game = 1
    replay = 2
    lower_difficulty = 3
}

function run_out_of_time() {
    set_game_simtime_year(city_end_year())
    set_city_victory_state(mission_state())
    check_equal(city_victory_state(), VictoryState.lost, "the mission after its last year")
}

function lose_by_time() {
    run_out_of_time()
    check(!city_victory().lost_by_population, "the time limit loses the mission")
    victory_handle_outcome()
    check(!city_mission_fired_message_shown(), "the defeat popup does not come")
    set_city_victory_lost_can_replay(true)
    test_pump_frames(6)
    check_equal(defeat_choice(), int(DefeatChoice.lower_difficulty), "the choice after the defeat")
}

function check_lowered(difficulty, end_year : int) {
    send_window_event(WINDOW, "lower_difficulty")
    check_equal(game_difficulty(), difficulty, "the lowered difficulty")
    check_equal(city_end_year(), end_year, "the end year of the difficulty {difficulty}")
}

[export]
function run_test() {
    test_ensure_city_session()
    let difficulty = game_difficulty()
    clear_win_criteria()
    set_win_criteria_population_enabled(1)
    set_win_criteria_population_goal(1000000)
    set_win_criteria_time_limit_enabled(1)
    set_win_criteria_time_limit_years(5)
    test_scenario_init_max_year()
    let last_year = scenario_criteria_max_year()

    set_difficulty(NORMAL)
    set_city_mission_fired_message_shown(false)
    check_equal(city_end_year(), last_year, "the end year on Normal")
    lose_by_time()
    check_log("[test-marker] mission_lost_options:{int(DefeatChoice.lower_difficulty)}")
    check_lowered(EASY, last_year + 2)
    check_equal(mission_state(), VictoryState.none, "the city goes on")

    lose_by_time()
    check_lowered(VERY_EASY, last_year + 7)

    run_out_of_time()
    check(defeat_shows_popup(), "the defeat popup comes first on Very Easy")
    set_city_victory_lost_by_population(false)
    set_city_victory_lost_can_replay(true)
    check_equal(defeat_choice(), int(DefeatChoice.replay), "the choice on Very Easy")
    set_city_victory_lost_can_replay(false)
    check_equal(defeat_choice(), int(DefeatChoice.new_game), "the choice on Very Easy without a save to replay")

    set_difficulty(HARD)
    lower_difficulty()
    check_equal(game_difficulty(), EASY, "Hard lowers to Easy")

    set_difficulty(difficulty)
    set_city_mission_fired_message_shown(false)
    set_city_victory_state(VictoryState.none)
    ui_window_city_show()
    test_pump_frames(2)
}
