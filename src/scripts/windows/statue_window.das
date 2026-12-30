module statue_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowStatue : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.small_statue)
            ui.add_related(BuildingType.medium_statue)
            ui.add_related(BuildingType.large_statue)

            OuterPanel background { size = (29, 17) }

            Text title {
                pos = (0, 16)
                size = (px(28), px(1))
                text = "$\{building.name\}"
                font = Font.large_black_on_light
                align = "center"
            }

            Text warning_text {
                pos = (20, 46)
                text = "$\{text.1\}"
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            CloseButton button_close {}
            HelpButton button_help {}
        }
    }

    function init(bid : int) {
    }
}

[window(kind=building_info_window)]
struct InfoWindowTriumphalArch : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            help_id = "message_building_garden_plaze_statue"
            ui.add_related(BuildingType.reserved_triumphal_arch_56)
            add_plain_description(ui, "$\{80.2\}", "$\{80.3\}")
        }
    }

    function init(bid : int) {
        play_speech("Wavs/STATUE1.WAV")
    }
}
