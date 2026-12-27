module architect_post_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowArchitectPost : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.architect_post)

            InnerPanel inner_panel {
                pos = (16, 136)
                size = (27, 4)
            }

            self.add_workers(ui)
        }
    }

    function init(bid : int) {
        w.warning_text.text = walker_state(get_building(bid))
    }
}
