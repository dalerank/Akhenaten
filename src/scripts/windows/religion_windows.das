module religion_windows

require building_info_window

function god_portrait(building_type : BuildingType) : int {
    let offset = (
        building_type == BuildingType.temple_osiris || building_type == BuildingType.shrine_osiris ? 21
        : building_type == BuildingType.temple_ra || building_type == BuildingType.shrine_ra ? 22
        : building_type == BuildingType.temple_ptah || building_type == BuildingType.shrine_ptah ? 23
        : building_type == BuildingType.temple_seth || building_type == BuildingType.shrine_seth ? 24
        : building_type == BuildingType.temple_bast || building_type == BuildingType.shrine_bast ? 25
        : 0
    )
    return offset == 0 ? 0 : image_id(Pack.unloaded, 21, offset)
}

struct SanctuaryWindow : BuildingInfoWindow {
    function add_overlay_button(var ui : WindowParams) {
        ui {
            Button show_overlay {
                margin = Margin(right = -64, bottom = -40)
                size = (23, 23)
                textfn = "overlay_text"
            }
        }
    }

    function show_god(building_type : BuildingType) {
        let portrait = god_portrait(building_type)
        if (portrait != 0) {
            w.god_image.image = portrait
        }
    }
}

struct TempleWindow : SanctuaryWindow {
    function config(var ui : WindowParams) {
        ui {
            OuterPanel background { size = (29, 18) }

            Text title {
                pos = (0, 16)
                size = (px(29), 13)
                text = "$\{building.name\}"
                font = Font.large_black_on_light
                align = "center"
            }

            InnerPanel inner_panel {
                pos = (16, 56)
                size = (27, 4)
            }

            Image workers_img {
                pos = (40, 70)
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = (70, 74)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
                text = employees_line(" ")
            }

            Text workers_desc {
                pos = (70, 90)
                font = Font.normal_black_on_dark
            }

            HelpButton button_help {}
            CloseButton button_close {}

            self.add_overlay_button(ui)

            Image god_image { pos = (190, 134) }

            Button mothball {
                margin = Margin(right = -90, bottom = -40)
                size = (23, 23)
                textfn = "mothball_text"
            }
        }
    }

    function init(bid : int) {
        self.show_god(get_building(bid).building_type)
    }
}

[window(kind=building_info_window)]
struct InfoWindowTemple : TempleWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.temple_osiris)
        ui.add_related(BuildingType.temple_ra)
        ui.add_related(BuildingType.temple_ptah)
        ui.add_related(BuildingType.temple_seth)
        ui.add_related(BuildingType.temple_bast)
    }
}

[window(kind=building_info_window)]
struct InfoWindowTempleComplex : TempleWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.temple_complex_osiris)
            ui.add_related(BuildingType.temple_complex_ra)
            ui.add_related(BuildingType.temple_complex_ptah)
            ui.add_related(BuildingType.temple_complex_seth)
            ui.add_related(BuildingType.temple_complex_bast)

            Text title {
                pos = (0, 16)
                size = (px(29), 13)
                font = Font.large_black_on_light
                align = "center"
            }

            Text workers_text {
                pos = (70, 74)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
                text = employees_line()
            }
        }
    }
}

[window(kind=building_info_window)]
struct InfoWindowShrine : SanctuaryWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.shrine_osiris)
            ui.add_related(BuildingType.shrine_ra)
            ui.add_related(BuildingType.shrine_ptah)
            ui.add_related(BuildingType.shrine_seth)
            ui.add_related(BuildingType.shrine_bast)

            OuterPanel background { size = (29, 14) }

            Text title {
                pos = (0, 16)
                size = (px(29), 13)
                font = Font.large_black_on_light
                align = "center"
            }

            Text warning_text {
                pos = (20, 46)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            Image god_image { pos = (190, 94) }

            self.add_overlay_button(ui)

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function init(bid : int) {
        let shrine = get_building(bid).building_type
        let title = (
            shrine == BuildingType.shrine_osiris ? 0
            : shrine == BuildingType.shrine_ra ? 2
            : shrine == BuildingType.shrine_ptah ? 4
            : shrine == BuildingType.shrine_seth ? 6
            : 8
        )
        self.show_god(shrine)
        let show_text = game_feature("gameui_enhanced_shrine_info")
        w.title.enabled = show_text
        w.warning_text.enabled = show_text
        if (show_text) {
            w.title.text = loc(161, title)
            w.warning_text.text = loc(161, title + 1)
        }
    }
}

[window(kind=building_info_window)]
struct InfoWindowOracle : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            help_id = "message_building_shrine_and_temple"
            ui.add_related(BuildingType.oracle)
            add_plain_description(ui, "$\{110.0\}", "$\{110.1\}")
        }
    }

    function init(bid : int) {
        play_speech("Wavs/tem_osiris_s.wav")
    }
}
