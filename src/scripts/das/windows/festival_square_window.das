module festival_square_window

require building_info_window

[window(kind=building_info_window)]
struct FestivalSquareInfoWindow : BuildingInfoWindow {
    shown_festival : int = -1

    function config(var p : WindowParams) {
        p.add_related(BuildingType.festival_square)
        p.add("background", OuterPanel(size = int2(29, 16)))
        p.add("title", Text(text = "#festival_square_info_title", pos = int2(0, 10), size = int2(px(29), 0),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning", Text(pos = int2(32, 36), wrap = px(26), text = "$\{text.1\}",
            font = Font.normal_black_on_light, multiline = true))
        p.add("workers_panel", InnerPanel(pos = int2(16, 96), size = int2(27, 7)))
        p.add("fest_months_last", Text(pos = int2(32, 112), size = int2(px(25), 20),
            text = "$\{city.months_since_festival\} $\{8.5\} $\{58.15\}", font = Font.normal_white_on_dark,
            align = "center"))
        p.add("hold_festival", Button(pos = int2(60, 134), size = int2(px(22), 25),
            font = Font.normal_white_on_dark, text = "$\{58.16\}"))
        p.add("planed_festival", Text(pos = int2(102, 134), font = Font.normal_black_on_dark, align = "center"))
        p.add("festival_advice", Text(pos = int2(36, 164), wrap = 400, font = Font.normal_white_on_dark,
            multiline = true))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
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
