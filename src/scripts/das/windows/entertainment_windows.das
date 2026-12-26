module entertainment_windows

require building_info_window

function shows_count(group, count : int) : string {
    return "{loc(group, 6)} {loc(8, 44)} {count}"
}

[window(kind=building_info_window)]
struct InfoWindowSenetHouse : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.senet_house)
        p.add("advice", Text(pos = int2(36, 164), wrap = 400, font = Font.normal_black_on_dark, multiline = true))
    }

    function init(bid : int) {
        var b & = get_building(bid)
        let shows = b.entertainment()
        let group = b.meta_text_id
        let visits = int(shows.juggler_visited)
        w.warning_text.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers <= 0 ? loc(group, 4)
            : int(shows.num_shows) == 0 ? loc(group, 2)
            : visits != 0 ? loc(group, 3)
            : loc(group, 0)
        )
        w.workers_desc.text = loc(group, b.worker_percentage > 0 ? 3 : 2)
        w.advice.text = visits > 0 ? shows_count(group, 2 * visits) : loc(group, 5)
    }
}

[window(kind=building_info_window)]
struct InfoWindowBooth : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.booth)
        p.add("background", OuterPanel(size = int2(29, 16)))
        self.add_workers_panel(p, int2(16, 110), int2(27, 6), workers_line(" "))
        p.add("play_text", Text(pos = int2(32, 162), font = Font.normal_black_on_dark, multiline = true,
            wrap = px(24)))
    }

    function init(bid : int) {
        var b & = get_building(bid)
        let shows = b.entertainment()
        let group = b.meta_text_id
        let visits = int(shows.juggler_visited)
        w.warning_text.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers <= 0 ? loc(group, 4)
            : int(shows.num_shows) == 0 ? loc(group, 2)
            : visits != 0 ? loc(group, 3)
            : loc(group, 1)
        )
        w.play_text.text = visits > 0 ? shows_count(group, visits) : loc(group, 5)
    }
}

[window(kind=building_info_window)]
struct InfoWindowBandstand : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.bandstand)
        p.add("background", OuterPanel(size = int2(29, 20)))
        p.add("title", Text(pos = int2(0, 16), text = "$\{building.name\}", size = int2(px(28), px(1)),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(pos = int2(20, 46), text = "$\{text.1\}", wrap = px(27),
            font = Font.normal_black_on_light, multiline = true))
        p.add("inner_panel", InnerPanel(pos = int2(16, 116), size = int2(27, 8)))
        p.add("play_text", Text(pos = int2(32, 162), font = Font.normal_black_on_dark, multiline = true,
            wrap = px(24)))
        p.add("play2_text", Text(pos = int2(32, 182), font = Font.normal_black_on_dark, multiline = true,
            wrap = px(24)))
        p.add("workers_img", Image(pack = Pack.general, id = 134, offset = 14, pos = int2(40, 122)))
        p.add("workers_text", Text(pos = int2(70, 130), font = Font.normal_black_on_dark,
            text = workers_line(" ")))
        p.add("workers_desc", Text(pos = int2(70, 142), font = Font.normal_black_on_dark, multiline = true,
            wrap = px(24)))
    }

    function init(bid : int) {
        var b & = get_building(bid)
        let shows = b.entertainment()
        let group = b.meta_text_id
        let count = int(shows.num_shows)
        let juggler = int(shows.juggler_visited)
        let musician = int(shows.musician_visited)
        w.warning_text.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : b.num_workers <= 0 ? loc(group, 6)
            : count == 0 ? loc(group, 2)
            : count == 2 ? loc(group, 3)
            : juggler != 0 ? loc(group, 5)
            : musician != 0 ? loc(group, 4)
            : loc(group, 1)
        )
        w.play_text.text = juggler > 0 ? "{loc(group, 10)} {loc(8, 44)} {juggler}" : loc(group, 9)
        w.play2_text.text = (musician > 0
            ? "{loc(group, 8)} {loc(8, 44)} {musician}\n{loc(72, 7 + int(shows.play_index))}"
            : loc(group, 7))
    }
}
