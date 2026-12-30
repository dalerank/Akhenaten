module population

require game/script_events

[on_event]
function on_population_changed(ev : event_population_changed) {
    print("Population changed! New value: {ev.value}\n")
}
