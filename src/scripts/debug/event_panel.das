module event_panel

require engine_natives
require game/windows/window_base

let TRIGGER_ONCE = int8(0)

function events_panel() {
    if (!imgui_tree_node("Events")) {
        return
    }
    imgui_begin_table("split")
    var index = 0
    while (index < scenario_events_count()) {
        let id = int(scenario_event_fields(index).event_id)
        imgui_tree_row(id, "Event {id}", false) $() {
            event_rows(index)
        }
        index++
    }
    imgui_end_table()
    imgui_tree_pop()
}

function event_rows(index : int) {
    var event & = unsafe(scenario_event_fields(index))
    show_row("event_id", event.event_id)
    if (button_row("Execute")) {
        event.time_year = int16(int(game_time().year) - city().start_year)
        event.time_month = int16(game_time().month)
        event.event_trigger_type = TRIGGER_ONCE
        process_scenario_events()
    }
    edit_row("tag_id", event.tag_id)
    show_row("<type>", "{event.type_name} [{int(event.kind)}]")
    edit_row("time", event.time_year)
    edit_row("month", event.time_month)
    show_row("date", "{month_text(int(event.time_month))} {int(event.time_year) + city().start_year} {loc("#AD")}")
    edit_row("months_initial", event.months_initial)
    edit_row("quest_months_left", event.quest_months_left)
    show_row("<event_state>", "{event.state_name} [{int(event.event_state)}]")
    edit_row("event_state", event.event_state)
    edit_row("is_overdue", event.is_overdue)
    edit_row("is_active", event.is_active)
    edit_row("can_comply_dialog_shown", event.can_comply_dialog_shown)
    edit_row("phrase_var", event.phrase_var)
    edit_row("on_too_late_action", event.on_too_late_action)
    edit_row("on_defeat_action", event.on_defeat_action)
    edit_row("sender_faction", event.sender_faction)
    show_row("<event_trigger_type>", "{event.trigger_name} [{int(event.event_trigger_type)}]")
    edit_row("event_trigger_type", event.event_trigger_type)
    if (event.kind == EventType.request) {
        show_row("<item.value>", "{as_resource(int(event.item_value))} [{int(event.item_value)}]")
    }
    edit_row("item.value", event.item_value)
    edit_row("item.f_fixed", event.item_fixed)
}
