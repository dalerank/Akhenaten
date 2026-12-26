module roadblock_info_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowRoadblock : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.roadblock)
        p.add("background", OuterPanel(size = int2(29, 17)))
        p.add("title", Text(pos = int2(0, 12), size = int2(px(28), 0), font = Font.large_black_on_light,
            align = "center"))
        p.add("warning_text", Text(pos = int2(32, 56), wrap = px(27), font = Font.normal_black_on_light,
            multiline = true))
        p.add("orders", Button(margin = Margin(left = 80, bottom = -34), size = int2(304, 20), text = "$\{98.5\}",
            onclick_event = "open_orders_window"))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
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
