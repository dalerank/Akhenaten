module infrastructure_window

require building_info_window

[window(kind=building_info_window)]
struct InfrastructureCommonInfoWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.firehouse)

            OuterPanel background { size = (29, 20) }

            InnerPanel inner_panel {
                pos = (16, 136)
                size = (27, 4)
            }

            self.add_workers(ui)

            Text description {
                pos = (20, 210)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.warning_text.text = walker_state(b)
        w.description.text = loc(b.meta_text_id, 1)
    }
}
