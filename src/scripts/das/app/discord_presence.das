module discord_presence

require engine_natives
require game/script_events

let FIRST_MISSION_TITLE = 200
let UNNAMED_CITY = "Akhenaten"
let EGYPTIAN_MONTHS = fixed_array(
    "Thoth", "Paopi", "Hathor", "Choiak", "Tybi", "Mekhir", "Phamenoth",
    "Pharmuthi", "Pachons", "Payni", "Epiphi", "Mesore"
)

function city_title(scenario : int) : string {
    let title = scenario >= 0 ? lang_message_title_text(FIRST_MISSION_TITLE + scenario) : ""
    if (!empty(title)) {
        return title
    }
    let player = city().open_play ? city_player_name() : ""
    if (!empty(player)) {
        return player
    }
    return empty(scenario_name()) ? UNNAMED_CITY : scenario_name()
}

[on_event]
function on_level_post_load(ev : event_level_post_load) {
    discord_rpc_set_activity(city_title(ev.scenario_id), "")
}

[on_event]
function on_month(ev : event_advance_month) {
    let month = ev.month >= 0 && ev.month < length(EGYPTIAN_MONTHS) ? EGYPTIAN_MONTHS[ev.month] : ""
    discord_rpc_set_activity(city_title(mission().id), "Year {ev.years_since_start + 1}, {month}")
}
