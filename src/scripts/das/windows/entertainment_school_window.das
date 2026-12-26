module entertainment_school_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowEntertainment : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.juggler_school)
        p.add_related(BuildingType.conservatory)
        p.add_related(BuildingType.dance_school)
        p.add("background", OuterPanel(size = int2(29, 17)))
        p.add("title", Text(pos = int2(0, 12), size = int2(px(29), 25), font = Font.large_black_on_light,
            align = "center"))
        p.add("warning_text", Text(pos = int2(32, 46), wrap = px(26), text = "$\{text.1\}",
            font = Font.normal_black_on_light, multiline = true))
        p.add("inner_panel", InnerPanel(pos = int2(16, 116), size = int2(27, 5)))
        p.add("workers_img", Image(pack = Pack.general, id = 134, offset = 14, pos = int2(40, 126)))
        p.add("workers_text", Text(pos = int2(70, 124), text = workers_line(), font = Font.normal_black_on_dark,
            multiline = true, wrap = px(24)))
        p.add("workers_desc", Text(pos = int2(70, 144), font = Font.normal_black_on_dark, wrap = px(24),
            multiline = true))
        for (id, slot, left in fixed_array("first_advisor", "second_advisor", "third_advisor"), 0..3,
            fixed_array(42, 64, 96)) {
            p.add(id, ImageButton(margin = Margin(left = left, bottom = -40), size = int2(28, 28),
                pack = Pack.general, id = 106, param1 = slot, onclick_event = "show_advisor"))
        }
        p.add("show_overlay", Button(margin = Margin(right = -64, bottom = -40), size = int2(23, 23),
            textfn = "overlay_text"))
        p.add("mothball", Button(margin = Margin(right = -90, bottom = -40), size = int2(23, 23),
            textfn = "mothball_text"))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
    }
}
