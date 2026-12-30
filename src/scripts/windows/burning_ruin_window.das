module burning_ruin_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowBurningRuin : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.burning_ruin)

            OuterPanel background { size = (29, 18) }

            Text title {
                pos = (0, 16)
                size = (px(29), 20)
                text = "$\{111.0\}"
                font = Font.large_black_on_light
                align = "center"
            }

            Text warning_text {
                pos = (0, 46)
                size = (px(29), 20)
                wrap = px(29)
                align = "center"
                font = Font.normal_black_on_light
            }

            Text subtitle {
                pos = (32, 66)
                size = (px(27), -1)
                text = "$\{111.1\}"
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function init(bid : int) {
        w.warning_text.text = loc(41, int(map_rubble_building_type(bid)))
    }
}
