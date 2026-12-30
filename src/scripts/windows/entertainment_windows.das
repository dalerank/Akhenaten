module entertainment_windows

require building_info_window

function shows_count(group, count : int) : string {
    return "{loc(group, 6)} {loc(8, 44)} {count}"
}

[window(kind=building_info_window)]
struct InfoWindowSenetHouse : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.senet_house)

            Text advice {
                pos = (36, 164)
                wrap = 400
                font = Font.normal_black_on_dark
                multiline = true
            }
        }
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
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.booth)

            OuterPanel background { size = (29, 16) }

            self.add_workers_panel(ui, int2(16, 110), int2(27, 6), workers_line(" "))

            Text play_text {
                pos = (32, 162)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }
        }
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
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.bandstand)

            OuterPanel background { size = (29, 20) }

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

            InnerPanel inner_panel {
                pos = (16, 116)
                size = (27, 8)
            }

            Text play_text {
                pos = (32, 162)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }

            Text play2_text {
                pos = (32, 182)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }

            Image workers_img {
                pos = (40, 122)
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = (70, 130)
                font = Font.normal_black_on_dark
                text = workers_line(" ")
            }

            Text workers_desc {
                pos = (70, 142)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }
        }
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
