module info_window

require window_base public

struct InfoWindow : WindowBase {
    function on_help() {
        let info & = object_info()
        if (!empty(info.help_link)) {
            ui_window_message_dialog(info.help_link)
        } elif (info.help_id > 0) {
            ui_window_message_dialog(lang_get_message_id(info.help_id))
        } else {
            ui_window_message_dialog("message_table_of_contents")
        }
    }

    function on_go_back() {
        ui_window_city_show()
    }
}
