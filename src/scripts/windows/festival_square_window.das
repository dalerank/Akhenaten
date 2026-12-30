module festival_square_window

require building_info_window

[window(kind=building_info_window)]
struct FestivalSquareInfoWindow : BuildingInfoWindow {
    shown_festival : int = -1

    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.festival_square)

            OuterPanel background { size = (29, 16) }

            Text title {
                pos = (0, 10)
                size = (px(29), 0)
                text = "#festival_square_info_title"
                font = Font.large_black_on_light
                align = "center"
            }

            Text warning {
                pos = (32, 36)
                wrap = px(26)
                text = "$\{text.1\}"
                font = Font.normal_black_on_light
                multiline = true
            }

            InnerPanel workers_panel {
                pos = (16, 96)
                size = (27, 7)
            }

            Text fest_months_last {
                pos = (32, 112)
                size = (px(25), 20)
                text = "$\{city.months_since_festival\} $\{8.5\} $\{58.15\}"
                font = Font.normal_white_on_dark
                align = "center"
            }

            Button hold_festival {
                pos = (60, 134)
                size = (px(22), 25)
                font = Font.normal_white_on_dark
                text = "$\{58.16\}"
            }

            Text planed_festival {
                pos = (102, 134)
                font = Font.normal_black_on_dark
                align = "center"
            }

            Text festival_advice {
                pos = (36, 164)
                wrap = 400
                font = Font.normal_white_on_dark
                multiline = true
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function init(bid : int) {
        shown_festival = -1
    }

    function on_hold_festival() {
        if (city().festival_size == 0) {
            emit(event_show_window(id = "hold_festival_window"))
        }
    }

    function draw() {
        let size = city().festival_size
        if (size == shown_festival) {
            return
        }
        shown_festival = size
        w.hold_festival.enabled = size == 0
        if (size == 0) {
            w.planed_festival.text = ""
            w.hold_festival.text = loc(58, 16)
            w.festival_advice.text = loc(58, 18 + self.advice())
            return
        }
        let months = city().festival_months_left
        w.planed_festival.text = "{loc(58, 34)} {loc(160, (city().month + months) % 12)}"
        w.festival_advice.text = loc(295, fixed_array(0, 10, 20, 31)[clamp(size, 0, 3)] + months - 1)
    }

    function advice() : int {
        let months = city().months_since_festival
        return months <= 1 ? 0 : min((months - 1) / 6 + 1, 6)
    }
}
