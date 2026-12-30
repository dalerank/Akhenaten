require tests/integral_test

let TIMNA = 5
let BEHDET = 6
let SELIMA = 8
let CHOICE = "mission_choice_window"
let BRIEFING = "mission_briefing_window"

[export]
function run_test() {
    open_mission_fork(TIMNA)
    test_pump_frames(5)
    check(ui_window_is(CHOICE), "the choice opens after Timna")

    send_window_event(CHOICE, "choose", 0)
    test_pump_frames(2)
    check(ui_window_is(BRIEFING), "the choice opens a briefing")
    check_equal(scenario_campaign_scenario_id(), BEHDET, "the mission of the briefing")

    send_window_event(BRIEFING, "go_back")
    test_pump_frames(2)
    check(ui_window_is(CHOICE), "the briefing leads back to the choice")

    game_load_mission(SELIMA, 1)
    test_pump_frames(5)
    send_window_event(BRIEFING, "go_back")
    test_pump_frames(2)
    check(ui_window_is(BRIEFING), "the briefing of Selima stays open")
}
