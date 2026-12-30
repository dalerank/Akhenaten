module victory

require engine_natives
require game/script_events

let DIFFICULTY_VERY_EASY = 0
let DIFFICULTY_EASY = 1
let TIME_LIMIT_EXTRA_YEARS = fixed_array(7, 2, 0, 0, 0)
let LOWERED_DIFFICULTY_MAX = DIFFICULTY_EASY
let OVERRUN_EXTRA_ENEMIES = 2
let OVERRUN_POPULATION_SHARE = 4

enum DefeatChoice {
    new_game = 1
    replay = 2
    lower_difficulty = 3
}

struct GoalCount {
    total : int
    missed : int

    function check(goal : WinGoal; value : int) {
        if (goal.enabled) {
            total++
            missed += value < goal.goal ? 1 : 0
        }
    }
}

function count_goals() : GoalCount {
    let win & = unsafe(win_criteria())
    var goals = GoalCount()
    goals.check(win.culture, city().culture_rating)
    goals.check(win.prosperity, city().prosperity_rating)
    goals.check(win.population, population().current)
    goals.check(win.monuments, city().monument_rating)
    goals.check(win.kingdom, city().kingdom_rating)
    if (win.housing_count.goal != 0) {
        goals.check(win.housing_count, city_count_houses_at_least(win.housing_level.target))
    }
    if (win.monuments.enabled && !scenario_burial_provisions_complete()) {
        goals.missed++
    }
    if (!city_victory().script_goals_met) {
        goals.missed++
    }
    return goals
}

[script_call]
function city_end_year() : int {
    let extra_years = win_criteria().time_limit.enabled ? TIME_LIMIT_EXTRA_YEARS[game_difficulty()] : 0
    return scenario_criteria_max_year() + extra_years
}

function state_by_time(goals : GoalCount) : VictoryState {
    let goals_met = goals.total > 0 && goals.missed == 0
    let survival = win_criteria().survival_time.enabled
    let fixed_events = game_feature("gameplay_fix_editor_events")
    if (goals_met && !survival && !fixed_events) {
        return VictoryState.won
    }
    if (city().year < city_end_year()) {
        return goals_met && !survival ? VictoryState.won : VictoryState.none
    }
    if (win_criteria().time_limit.enabled) {
        return VictoryState.lost
    }
    if (goals_met || (survival && fixed_events && goals.total == 0)) {
        return VictoryState.won
    }
    return survival ? VictoryState.lost : VictoryState.none
}

function city_overrun() : bool {
    let enemies = city().invading_enemies
    let people = population().current
    if (enemies > 0 && people <= 0) {
        return true
    }
    return (enemies > army().soldier_figures + OVERRUN_EXTRA_ENEMIES
        && people < population().highest_ever / OVERRUN_POPULATION_SHARE)
}

[script_call]
function mission_state() : VictoryState {
    let goals = count_goals()
    city_victory().lost_by_population = city_overrun()
    if (goals.total == 0 && !win_criteria().time_limit.enabled && !win_criteria().survival_time.enabled) {
        return VictoryState.none
    }
    return city_victory().lost_by_population ? VictoryState.lost : state_by_time(goals)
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
    victory.state = mission_state()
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
    return (city_victory().lost_by_population || !win_criteria().time_limit.enabled
        || game_difficulty() < DIFFICULTY_EASY)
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
            city_victory().lost_can_replay = (mission().mode != ScenarioMode.custom_map
                || map_file_exists(mission().map_file))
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

[script_call]
function defeat_choice() : DefeatChoice {
    if (!city_victory().lost_can_replay) {
        return DefeatChoice.new_game
    }
    let easier = (!city_victory().lost_by_population && win_criteria().time_limit.enabled
        && game_difficulty() > DIFFICULTY_VERY_EASY)
    return easier ? DefeatChoice.lower_difficulty : DefeatChoice.replay
}

[script_call]
function lower_difficulty() {
    game_decrease_difficulty()
    while (game_difficulty() > LOWERED_DIFFICULTY_MAX) {
        game_decrease_difficulty()
    }
}

function continue_governing(months : int) {
    mission().has_won = 1
    mission().continue_months_left += months
    mission().continue_months_chosen = months
    kingdom().salary_rank = 0
    kingdom().salary_amount = 0
}

[script_call]
function city_score(months, monument_weight : int) : int {
    let time = double(max(months, 1))
    let weight = double(monument_weight)
    let ratings_sum = city().kingdom_rating + city().prosperity_rating + city().culture_rating
    let monuments = (weight / (time * time * 0.00015625lf)) * (weight * 20.0lf)
    let rating = double(ratings_sum) * (double(population().current) * 0.002lf)
    let funds = double(city_finance_treasury()) / (time * 0.03333333333333333lf)
    let score = (monuments + rating + funds) * ((double(game_difficulty()) + 1.0lf) * 0.3333333333333333lf)
    return int(int64(score)) - finance().cheated_money
}
