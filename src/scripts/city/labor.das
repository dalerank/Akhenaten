module labor

require engine_natives
require game/script_events

let WORKER_SHORTAGE_PCT = 15

[on_event]
function on_month(ev : event_advance_month) {
    let available = labor().available
    let needed = labor().needed
    let shortage = available != 0 ? calc_percentage(needed, available) : needed > 0 ? 100 : 0
    if (shortage >= WORKER_SHORTAGE_PCT) {
        add_warning("#city_needs_more_workers")
    }
}

[on_event]
function on_set_priority(ev : event_player_set_labor_priority) {
    city_labor_set_priority(int(ev.category), ev.priority)
}
