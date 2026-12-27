module mission_events

require engine_natives
require game/script_events

[on_event]
function on_level_post_load(ev : event_level_post_load) {
    if (ev.session_kind == SESSION_SAVE) {
        game_set_mission_options_locked(true)
    } elif (ev.session_kind == SESSION_MISSION) {
        game_set_mission_options_locked(false)
    }
}

[on_event]
function on_mission_start(ev : event_mission_start) {
    game_set_mission_options_locked(true)
}

[on_event]
function on_mission_won(ev : event_mission_won) {
    if (ev.next_scenario_id < 0) {
        campaign_carry_clear()
        return
    }
    campaign_carry_snapshot_troops()
    campaign_carry_snapshot_monuments()
}
