module window_defaults

require engine_natives

let BUILDING_INFO = "building_info_window"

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

function is_plain_window(kind : string) : bool {
    return kind == "modal_window" || kind == "window" || kind == "ui_window"
}

[script_call]
function window_default_event(kind, event : string) {
    if (event == "help") {
        if (kind == BUILDING_INFO) {
            show_info_help()
        } elif (is_plain_window(kind)) {
            window_show_help()
        }
    } elif (event == "go_back") {
        if (kind == BUILDING_INFO) {
            ui_window_city_show()
        } elif (is_plain_window(kind)) {
            window_go_back()
        }
    }
}
