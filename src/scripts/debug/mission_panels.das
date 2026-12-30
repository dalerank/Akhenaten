module mission_panels

require engine_natives
require game/city/victory

function mission_info_panel() {
    if (!imgui_tree_node("Mission Info")) {
        return
    }
    imgui_begin_table("MissionInfo")
    edit_row("scenario_id", mission().id)
    show_row("campaign_id", game_campaign_id_for_scenario(mission().id))
    edit_row("mission_rank", mission().rank)
    edit_row("starting_kingdom", mission().starting_kingdom)
    edit_row("personal_savings", kingdom().personal_savings)
    show_row("scenario_mode", int(mission().mode))
    check_row("is_custom", mission().mode != ScenarioMode.normal)
    imgui_end_table()
    imgui_tree_pop()
}

function goal_row(name : string; value : int; goal : WinGoal) {
    if (goal.enabled) {
        check_row("{name}: {value} / {goal.goal}", value >= goal.goal)
    }
}

function victory_status_panel() {
    if (!imgui_tree_node("Victory Status")) {
        return
    }
    let state = city_victory().state
    let win & = unsafe(win_criteria())
    imgui_begin_table("VictoryStatus")
    show_row("victory_state", state == VictoryState.won ? "WON" : state == VictoryState.lost ? "LOST" : "None")
    edit_row("force_win", city_victory().force_win)
    edit_row("force_lost", city_victory().force_lost)
    debug_feature_bool("gameopt_disable_victory", "disable_victory")
    goal_row("population", population().current, win.population)
    goal_row("culture", city().culture_rating, win.culture)
    goal_row("prosperity", city().prosperity_rating, win.prosperity)
    goal_row("monuments", city().monument_rating, win.monuments)
    goal_row("kingdom", city().kingdom_rating, win.kingdom)
    goal_row("housing[lvl {win.housing_level.goal}]", city_count_houses_at_least(win.housing_level.target),
        win.housing_count)
    if (win.time_limit.enabled) {
        let years_left = city_end_year() - city().year
        check_row("time_limit: {years_left} years left", years_left > 0)
    }
    if (win.survival_time.enabled) {
        let years_left = scenario_criteria_max_year() - city().year
        check_row("survival_time: {years_left} years left", years_left <= 0)
    }
    imgui_end_table()
    imgui_tree_pop()
}

function victory_reasons_panel() {
    if (!imgui_tree_node("Victory Reasons")) {
        return
    }
    if (city_victory_goals_count() > 0) {
        imgui_begin_table("VictoryReasons")
        for (i in range(city_victory_goals_count())) {
            check_row(city_victory_goal_name(i), city_victory_goal_met(i))
        }
        imgui_end_table()
    }
    imgui_tree_pop()
}

function migration_caps_panel() {
    if (!imgui_tree_node("Migration Caps") || migration_caps_count() == 0) {
        return
    }
    imgui_begin_table("MigrationCaps")
    each_migration_cap($(reason : string; cap : int) {
        show_row(reason, cap)
    })
    imgui_end_table()
    imgui_tree_pop()
}

function mission_variables_panel() {
    if (!imgui_tree_node("Mission Variables")) {
        return
    }
    if (mission_vars_count() > 0) {
        imgui_begin_table("MissionVars")
        each_mission_var($(name : string; value : SettingValue) {
            show_row(name, value)
        })
        imgui_end_table()
    }
    imgui_tree_pop()
}
