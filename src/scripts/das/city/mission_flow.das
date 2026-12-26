module mission_flow

require engine_natives
require game/script_events

let NO_MISSION = -1
let RANK_AFTER_CAMPAIGN = 2

[script_call]
function mission_playable(id : int) : bool {
    return id >= 0 && mission_card(id).found && game_mission_is_valid(id)
}

function fork_branches(host : int) : array<int> {
    let card & = unsafe(mission_card(host))
    var branches : array<int>
    for (i in 0..card.branches) {
        if (mission_playable(card.branch(i).id)) {
            branches.push(i)
        }
    }
    return <- branches
}

function is_branch_of(host, id : int) : bool {
    let card & = unsafe(mission_card(host))
    for (i in fork_branches(host)) {
        if (card.branch(i).id == id) {
            return true
        }
    }
    return false
}

[script_call]
function next_mission_id(completed : int) : int {
    if (mission().mode != ScenarioMode.normal) {
        return NO_MISSION
    }
    let card & = unsafe(mission_card(completed))
    if (card.next_mission == 0 && card.branches > 0) {
        return NO_MISSION
    }
    let next = card.next_mission != 0 ? card.next_mission : completed + 1
    return mission_playable(next) ? next : NO_MISSION
}

[script_call]
function open_mission_fork(host : int) {
    if (!mission_playable(host)) {
        emit(event_show_main_menu(play_intro = true))
        return
    }
    let branches <- fork_branches(host)
    if (length(branches) > 1) {
        set_mission_fork_host(host)
        emit(event_show_window(id = "mission_choice_window"))
    } else {
        game_load_mission(empty(branches) ? host : mission_card(host).branch(branches[0]).id, 1)
    }
}

function campaign_ends_with(completed : int) : bool {
    return (mission().mode == ScenarioMode.normal && empty(fork_branches(completed))
        && next_mission_id(completed) == NO_MISSION)
}

function leave_finished_city() {
    mission().has_won = 0
    mission().continue_months_left = 0
    mission().continue_months_chosen = 0
    game_undo_disable()
}

function advance_to_next_mission() {
    let completed = mission().id
    let campaign = mission().mode == ScenarioMode.normal
    let fork = !empty(fork_branches(completed))
    let next = fork ? completed : next_mission_id(completed)
    if (campaign) {
        keep_savings_for_campaign(next == NO_MISSION ? 0 : kingdom().personal_savings)
    }
    emit(event_mission_won(scenario_id = completed, next_scenario_id = next))
    mission().rank++
    restore_campaign_player_name()
    leave_finished_city()
    city_set_current_overlay(Overlay.none)
    if (fork) {
        open_mission_fork(completed)
    } elif (next != NO_MISSION) {
        game_load_mission(next, 1)
    } else {
        emit(event_show_main_menu(play_intro = true))
        if (campaign) {
            scenario_init()
            mission().rank = RANK_AFTER_CAMPAIGN
        }
    }
}

function replay_mission() {
    ui_city_planner_reset()
    if (mission().mode == ScenarioMode.custom_map) {
        if (game_load_map(mission().map_file, 0)) {
            game_start_loaded_file()
        } else {
            ui_window_city_show()
        }
        return
    }
    top_menu_clear()
    if (mission().mode == ScenarioMode.selected) {
        forget_previous_mission()
        game_load_mission(mission().id, 0)
        mission().mode = ScenarioMode.selected
        game_start_loaded_file()
    } else {
        game_load_mission(mission().id, 1)
    }
}
