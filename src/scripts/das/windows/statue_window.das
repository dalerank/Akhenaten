module statue_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowStatue : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.small_statue)
        p.add_related(BuildingType.medium_statue)
        p.add_related(BuildingType.large_statue)
        p.add("background", OuterPanel(size = int2(29, 17)))
        p.add("title", Text(pos = int2(0, 16), text = "$\{building.name\}", size = int2(px(28), px(1)),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(pos = int2(20, 46), text = "$\{text.1\}", wrap = px(27),
            font = Font.normal_black_on_light, multiline = true))
        p.add("button_close", CloseButton())
        p.add("button_help", HelpButton())
    }

    function init(bid : int) {
    }
}

[window(kind=building_info_window)]
struct InfoWindowTriumphalArch : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.help_id = "message_building_garden_plaze_statue"
        p.add_related(BuildingType.reserved_triumphal_arch_56)
        add_plain_description(p, "$\{80.2\}", "$\{80.3\}")
    }

    function init(bid : int) {
        play_speech("Wavs/STATUE1.WAV")
    }
}
