module batalion_info_window

require window_base

let FORMATION_BUTTON_STEP = 86

[window(kind=ui_window)]
struct BatalionInfoWindow : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            OuterPanel background { size = (34, 24) }

            Text title {
                pos = (0, 16)
                size = (px(31), 20)
                font = Font.large_black_on_light
                align = "center"
            }

            Image batalion_icon {
                pos = (30, 30)
                pack = Pack.general
                id = 127
            }

            Image morale_img {
                pos = (30, 50)
                pack = Pack.general
                id = 54
            }

            Text describe {
                pos = (30, 140)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(28)
            }

            self.add_number(ui, "soldiers", 60, 23)
            self.add_number(ui, "health", 80, 24)
            self.add_number(ui, "training", 100, 25)
            self.add_number(ui, "morale", 120, 36)
            self.add_formation(ui, "formation_1", 0, 0)
            self.add_formation(ui, "formation_2", 1, 1)
            self.add_formation(ui, "formation_3", 2, 2)
            self.add_formation(ui, "formation_4", 3, 3)
            self.add_formation(ui, "formation_5", 4, 7)
            self.add_formation(ui, "return_to_fort", 5, 4)

            InnerPanel inner_panel {
                pos = (16, 260)
                size = (32, 5)

                Text layout_header {
                    pos = (10, 10)
                    font = Font.normal_white_on_dark
                }

                Text layout_desc {
                    pos = (10, 26)
                    font = Font.normal_black_on_dark
                    multiline = true
                    wrap = px(29)
                }
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function add_number(var ui : WindowParams; name : string; y, text_id : int) {
        ui {
            Text "{name}_lb" {
                pos = (100, y)
                text = loc(138, text_id)
                font = Font.normal_black_on_light
            }

            Text "{name}_num" {
                pos = (290, y)
                font = Font.normal_black_on_light
            }
        }
    }

    function add_formation(var ui : WindowParams; name : string; index, offset : int) {
        ui {
            ImageButton "{name}" {
                pos = (FORMATION_BUTTON_STEP * index + 16, 174)
                pack = Pack.unloaded
                id = 34
                offset = offset
                offset_pressed = 0
                offset_focused = 0
                border = 1
            }
        }
    }
}
