module warning_panel

[config_table]
function warning_panel(var panel : warning_panel_t) {
    with (panel) {
        max_items = 5
        timeout_ms = 15000
        top_offset = 30
        message_width = 25
        message_interval = 25
    }
}
