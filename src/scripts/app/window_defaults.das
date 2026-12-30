module window_defaults

require engine_natives

function show_info_help() {
    let info & = object_info()
    if (!empty(info.help_link)) {
        ui_window_message_dialog(info.help_link)
    } elif (info.help_id > 0) {
        ui_window_message_dialog(lang_get_message_id(info.help_id))
    } else {
        ui_window_message_dialog("message_table_of_contents")
    }
}
