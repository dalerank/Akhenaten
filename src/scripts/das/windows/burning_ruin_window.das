module burning_ruin_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowBurningRuin : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.burning_ruin)
        p.add("background", OuterPanel(size = int2(29, 18)))
        p.add("title", Text(pos = int2(0, 16), text = "$\{111.0\}", size = int2(px(29), 20),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(pos = int2(0, 46), size = int2(px(29), 20), wrap = px(29), align = "center",
            font = Font.normal_black_on_light))
        p.add("subtitle", Text(pos = int2(32, 66), text = "$\{111.1\}", size = int2(px(27), -1), wrap = px(27),
            font = Font.normal_black_on_light, multiline = true))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
    }

    function init(bid : int) {
        w.warning_text.text = loc(41, int(map_rubble_building_type(bid)))
    }
}
