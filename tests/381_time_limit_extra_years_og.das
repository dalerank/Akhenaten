require tests/integral_test

// OG mission time rules (city/kingdom.c city_victory_check, widget/city_hud.c): a time limit gets 7 more years on
// Very Easy and 2 on Easy, a survival time none. Goals met before a time limit runs out win even in its last year;
// survival needs the goals met at its end year and waits until then; with no goals a time limit only loses. The
// time limit's defeat comes without the popup from Easy up, with it on Very Easy and for survival. The remake's
// gameplay_fix_editor_events keeps its own rule (a time limit loses even with the goals met).

let FIX_EDITOR_EVENTS = "gameplay_fix_editor_events"
let TIME_LIMIT_EXTRA_YEARS = fixed_array(7, 2, 0, 0, 0)
let VERY_EASY = 0
let NORMAL = 2

enum Goal {
    none
    met
    missed
}

enum Clock {
    time_limit
    survival
}

struct TimedMission {
    goal : Goal
    clock : Clock
    years_after_end : int
    state : VictoryState
}

let MISSIONS = fixed_array(
    TimedMission(goal = Goal.met, clock = Clock.time_limit, years_after_end = 0, state = VictoryState.won),
    TimedMission(goal = Goal.met, clock = Clock.time_limit, years_after_end = -1, state = VictoryState.won),
    TimedMission(goal = Goal.missed, clock = Clock.time_limit, years_after_end = 0, state = VictoryState.lost),
    TimedMission(goal = Goal.missed, clock = Clock.time_limit, years_after_end = -1, state = VictoryState.none),
    TimedMission(goal = Goal.none, clock = Clock.time_limit, years_after_end = -1, state = VictoryState.none),
    TimedMission(goal = Goal.none, clock = Clock.time_limit, years_after_end = 0, state = VictoryState.lost),
    TimedMission(goal = Goal.met, clock = Clock.survival, years_after_end = -1, state = VictoryState.none),
    TimedMission(goal = Goal.met, clock = Clock.survival, years_after_end = 0, state = VictoryState.won),
    TimedMission(goal = Goal.missed, clock = Clock.survival, years_after_end = 0, state = VictoryState.lost),
    TimedMission(goal = Goal.missed, clock = Clock.survival, years_after_end = -1, state = VictoryState.none))

function start_mission(goal : Goal; clock : Clock) {
    set_win_criteria_population_enabled(goal != Goal.none ? 1 : 0)
    set_win_criteria_population_goal(goal == Goal.met ? 0 : 1000000)
    set_win_criteria_time_limit_enabled(clock == Clock.time_limit ? 1 : 0)
    set_win_criteria_time_limit_years(5)
    set_win_criteria_survival_time_enabled(clock == Clock.survival ? 1 : 0)
    set_win_criteria_survival_time_years(5)
    test_scenario_init_max_year()
}

function check_state(goal : Goal; clock : Clock; years_after_end : int; want : VictoryState) {
    start_mission(goal, clock)
    set_game_simtime_year(city_end_year() + years_after_end)
    check_equal(mission_state(), want, "the state, goal {goal}, {clock}, {years_after_end} years after the end")
}

function check_popup(difficulty : int; time_limit, popup : bool) {
    set_difficulty(difficulty)
    set_win_criteria_time_limit_enabled(time_limit ? 1 : 0)
    check_equal(defeat_shows_popup(), popup, "the defeat popup, difficulty {difficulty}, time limit {time_limit}")
}

[export]
function run_test() {
    set_feature(FIX_EDITOR_EVENTS, false)
    test_ensure_city_session()
    let own_difficulty = game_difficulty()
    clear_win_criteria()

    for (extra, difficulty in TIME_LIMIT_EXTRA_YEARS, count()) {
        set_difficulty(difficulty)
        start_mission(Goal.missed, Clock.time_limit)
        check_equal(city_end_year(), scenario_criteria_max_year() + extra, "the time limit, difficulty {difficulty}")
        start_mission(Goal.missed, Clock.survival)
        check_equal(city_end_year(), scenario_criteria_max_year(), "the survival time, difficulty {difficulty}")
    }

    set_difficulty(NORMAL)
    for (mission in MISSIONS) {
        check_state(mission.goal, mission.clock, mission.years_after_end, mission.state)
    }

    set_city_mission_fired_message_shown(false)
    set_city_victory_lost_by_population(false)
    check_popup(VERY_EASY, true, true)
    check_popup(1, true, false)
    check_popup(4, true, false)
    check_popup(NORMAL, false, true)
    set_city_mission_fired_message_shown(true)
    set_difficulty(VERY_EASY)
    check(!defeat_shows_popup(), "the defeat popup comes once")

    set_feature(FIX_EDITOR_EVENTS, true)
    set_difficulty(NORMAL)
    check_state(Goal.met, Clock.time_limit, 0, VictoryState.lost)

    set_difficulty(own_difficulty)
    set_city_mission_fired_message_shown(false)
}
