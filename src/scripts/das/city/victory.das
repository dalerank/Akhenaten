module victory

require engine_natives
require game/script_events

let DIFFICULTY_EASY = 1

[config_table]
function victory_rules(var rules : victory_rules_t) {
    with (rules) {
        time_limit_extra_years.set(7, 2, 0, 0, 0)
        lost_population_extra_enemies = 2
        lost_population_fraction = 4
        lower_difficulty_max = 1
    }
}

[on_event]
function on_month(ev : event_advance_month) {
    if (mission().has_won != 0) {
        mission().continue_months_left--
    }
}

[script_call]
function victory_check() {
    if (city().open_play) {
        return
    }
    var victory & = unsafe(city_victory())
    victory.state = victory.determine_state()
    if (mission().has_won != 0) {
        victory.state = mission().continue_months_left <= 0 ? VictoryState.won : VictoryState.none
    }
    if (victory.force_win) {
        victory.state = VictoryState.won
    }
    if (victory.force_lost) {
        victory.state = VictoryState.lost
    }
    victory_handle_outcome()
}

[script_call]
function defeat_shows_popup() : bool {
    if (city_mission().fired_message_shown) {
        return false
    }
    return city_victory().lost_by_population || !time_limit_on() || game_difficulty() < DIFFICULTY_EASY
}

[script_call]
function victory_handle_outcome() {
    let state = city_victory().state
    if (state == VictoryState.none || game_feature("gameopt_disable_victory")) {
        return
    }
    city_planner_reset()
    if (state == VictoryState.lost) {
        if (defeat_shows_popup()) {
            city_mission().fired_message_shown = true
            popup_message("message_mission_defeat")
        } else {
            city_victory_lost_cleanup()
            emit(event_mission_end(won = false))
        }
        city_victory().force_win = false
        return
    }
    music_stop()
    if (city_mission().victory_message_shown) {
        emit(event_mission_end(won = true))
        city_victory().force_win = false
    } else {
        city_mission().victory_message_shown = true
        emit(event_show_window(id = "window_victory_dialog"))
    }
}
