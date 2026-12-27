module pavilion_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowPavilion : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.pavillion)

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

            for (id, y in fixed_array("play_text", "play2_text", "play3_text"), fixed_array(162, 182, 202)) {
                Text "{id}" {
                    pos = (32, y)
                    font = Font.normal_black_on_dark
                    multiline = true
                    wrap = px(24)
                }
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

    function shows_text(b : Building) : string {
        if (!b.has_road_access) {
            return loc(69, 25)
        }
        let shows = b.entertainment()
        if (shows == null) {
            return ""
        }
        let jugglers = int(shows.juggler_visited) > 0
        let musicians = int(shows.musician_visited) > 0
        let dancers = int(shows.dancer_visited) > 0
        return loc(b.meta_text_id,
            b.num_workers <= 0 ? 10
            : int(shows.num_shows) == 0 ? 2
            : int(shows.num_shows) == 2 ? 3
            : dancers && jugglers && !musicians ? 5
            : dancers && musicians && !jugglers ? 4
            : !dancers && musicians && jugglers ? 6
            : jugglers && !dancers && !musicians ? 7
            : musicians && (!dancers || !jugglers) ? 8
            : 0)
    }

    function show_line(group, first, days : int; extra : string = "") : string {
        return days > 0 ? "{loc(group, first + 1)} {loc(8, 44)} {days}{extra}" : loc(group, first)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        w.workers_desc.text = self.shows_text(b)
        let shows = b.entertainment()
        if (shows != null) {
            w.play_text.text = self.show_line(group, 11, int(shows.juggler_visited))
            w.play2_text.text = self.show_line(group, 13, int(shows.musician_visited),
                "\n{loc(72, 7 + int(shows.play_index))}")
            w.play3_text.text = self.show_line(group, 15, int(shows.dancer_visited))
        }
    }
}
