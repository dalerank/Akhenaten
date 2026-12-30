module info_window

require window_base public
require game/app/window_defaults

struct InfoWindow : WindowBase {
    function on_help() {
        show_info_help()
    }

    function on_go_back() {
        ui_window_city_show()
    }
}
