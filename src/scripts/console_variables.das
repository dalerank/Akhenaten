module console_variables

function edit_value(var args : ConsoleArgs; name : string; var value : auto(TT)&) {
    value = TT(args.int(int(value)))
    print("{name} {int(value)}\n")
}

function edit_flag(var args : ConsoleArgs; name : string; var value : bool&) {
    let text = args.text("")
    if (text == "1" || text == "on" || text == "true") {
        value = true
    } elif (text == "0" || text == "off" || text == "false") {
        value = false
    }
    print("{name} {value ? 1 : 0}\n")
}

[console_command]
function gameyear(var args : ConsoleArgs) {
    edit_value(args, "gameyear", game_time().year)
}

[console_command]
function gamemonth(var args : ConsoleArgs) {
    edit_value(args, "gamemonth", game_time().month)
}

[console_command]
function house_up_delay(var args : ConsoleArgs) {
    edit_value(args, "house_up_delay", house_update_delay())
}

[console_command]
function allow_span_ostrich(var args : ConsoleArgs) {
    edit_flag(args, "allow_span_ostrich", ostriches_allowed())
}

[console_command]
function figure_follow_refresh_ms(var args : ConsoleArgs) {
    edit_value(args, "figure_follow_refresh_ms", figure_follow_refresh_ms())
}

[console_command]
function figure_follow_size(var args : ConsoleArgs) {
    edit_value(args, "figure_follow_size", figure_follow_size())
}

[console_command]
function figure_follow_offset_x(var args : ConsoleArgs) {
    edit_value(args, "figure_follow_offset_x", figure_follow_offset_x())
}

[console_command]
function figure_follow_offset_y(var args : ConsoleArgs) {
    edit_value(args, "figure_follow_offset_y", figure_follow_offset_y())
}

[console_command]
function figure_small_image_x(var args : ConsoleArgs) {
    edit_value(args, "figure_small_image_x", figure_thumbnail_offset_x())
}

[console_command]
function figure_small_image_y(var args : ConsoleArgs) {
    edit_value(args, "figure_small_image_y", figure_thumbnail_offset_y())
}

[console_command]
function fill_figure_radius(var args : ConsoleArgs) {
    edit_value(args, "fill_figure_radius", figure_search_radius())
}

[console_command]
function debugrender(var args : ConsoleArgs) {
    var mode = debug_render_mode()
    edit_value(args, "debugrender", mode)
    set_debug_render_mode(mode)
}

[console_command]
function debugbuildingid(var args : ConsoleArgs) {
    var id = debug_building()
    edit_value(args, "debugbuildingid", id)
    set_debug_building(id)
}
