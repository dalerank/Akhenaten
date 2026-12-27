module entertainment_school_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowEntertainment : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.juggler_school)
            ui.add_related(BuildingType.conservatory)
            ui.add_related(BuildingType.dance_school)

            OuterPanel background { size = (29, 17) }

            Text title {
                pos = (0, 12)
                size = (px(29), 25)
                font = Font.large_black_on_light
                align = "center"
            }

            Text warning_text {
                pos = (32, 46)
                wrap = px(26)
                text = "$\{text.1\}"
                font = Font.normal_black_on_light
                multiline = true
            }

            InnerPanel inner_panel {
                pos = (16, 116)
                size = (27, 5)
            }

            Image workers_img {
                pos = (40, 126)
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = (70, 124)
                text = workers_line()
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }

            Text workers_desc {
                pos = (70, 144)
                font = Font.normal_black_on_dark
                wrap = px(24)
                multiline = true
            }

            for (id, slot, left in fixed_array("first_advisor", "second_advisor", "third_advisor"), 0..3,
                fixed_array(42, 64, 96)) {
                ImageButton "{id}" {
                    margin = Margin(left = left, bottom = -40)
                    size = (28, 28)
                    pack = Pack.general
                    id = 106
                    param1 = slot
                    onclick_event = "show_advisor"
                }
            }

            Button show_overlay {
                margin = Margin(right = -64, bottom = -40)
                size = (23, 23)
                textfn = "overlay_text"
            }

            Button mothball {
                margin = Margin(right = -90, bottom = -40)
                size = (23, 23)
                textfn = "mothball_text"
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }
}
