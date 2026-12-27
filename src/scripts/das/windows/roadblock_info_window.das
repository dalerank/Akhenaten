module roadblock_info_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowRoadblock : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.roadblock)

            OuterPanel background { size = (29, 17) }

            Text title {
                pos = (0, 12)
                size = (px(28), 0)
                font = Font.large_black_on_light
                align = "center"
            }

            Text warning_text {
                pos = (32, 56)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            Button orders {
                margin = Margin(left = 80, bottom = -34)
                size = (304, 20)
                text = "$\{98.5\}"
                onclick_event = "open_orders_window"
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function init(bid : int) {
        let group = get_building(bid).meta_text_id
        w.title.text = loc(group, 0)
        w.warning_text.text = loc(group, 1)
    }

    function on_open_orders_window() {
        emit(event_show_window(id = "roadblock_orders_window"))
    }
}
