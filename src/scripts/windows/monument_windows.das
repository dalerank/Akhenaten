module monument_windows

require building_info_window public
require strings

function first_note(notes : int[]) : int {
    for (note in notes) {
        if (note > 0) {
            return note
        }
    }
    return 0
}

struct MonumentWindow : BuildingInfoWindow {
    function add_frame(var ui : WindowParams; height : int; title : string = "$\{building.name\}") {
        ui {
            OuterPanel background { size = (29, height) }

            Text title {
                pos = (0, 16)
                size = (px(29), 20)
                text = title
                font = Font.large_black_on_light
                align = "center"
            }
        }
    }

    function add_line(var ui : WindowParams; name : string; y : int) {
        ui {
            Text "{name}" {
                pos = (32, y)
                size = (px(27), -1)
                wrap = px(27)
                multiline = true
                font = Font.normal_black_on_light
            }
        }
    }

    function add_progress(var ui : WindowParams) {
        ui {
            Text subtitle {
                pos = (32, 46)
                size = (px(27), -1)
                text = "$\{text.12\}"
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            Text progress_text {
                pos = (32, 66)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }

            self.add_line(ui, "warning_text", 96)
        }
    }

    function add_percent(var ui : WindowParams) {
        ui {
            self.add_progress(ui)

            Text progress_text {
                pos = (32, 66)
                size = (px(20), 20)
                font = Font.normal_black_on_light
            }

            Text progress_pct {
                pos = (200, 66)
                size = (px(8), 20)
                font = Font.normal_black_on_light
            }
        }
    }

    function add_material(var ui : WindowParams; name : string; material : Resource; pos : int2; width : int = 15) {
        ui {
            ResourceIcon "{name}_icon" {
                pos = pos
                resource = material
            }

            Text "{name}_text" {
                pos = pos + int2(38, 4)
                size = (px(width), 20)
                font = Font.normal_black_on_light
            }
        }
    }

    function add_workers_row(var ui : WindowParams; icon_pos, text_pos : int2) {
        ui {
            Image workers_img {
                pos = icon_pos
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = text_pos
                size = (px(10), 20)
                font = Font.normal_black_on_light
            }
        }
    }

    function add_buttons(var ui : WindowParams) {
        ui {
            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function show_progress(b : Building) {
        let done = b.monument_stage == -1
        w.progress_text.text = (
            done ? "" : "{b.monument_stage} / {b.monument_stages}    {b.monument_material_pct}%"
        )
    }

    function show_material(b : Building; name : string; material : Resource) {
        let needed = b.monument_stage == -1 ? 0 : b.monument_resource_need(material)
        w.element("{name}_icon").enabled = needed > 0
        w.element("{name}_text").text = (
            needed > 0 ? "{min(needed * b.monument_resource_pct(material) / 100, needed)} / {needed}" : ""
        )
    }

    function show_loads(name : string; progress : MonumentProgress; load_size : int; shown : bool = true) {
        let delivered = max(0, progress.material_total - progress.material)
        w.element("{name}_icon").enabled = shown
        w.element("{name}_text").text = (
            shown ? "{delivered / load_size} / {progress.material_total / load_size}" : ""
        )
    }

    function show_workers(b : Building) {
        let building = b.monument_stage != -1
        w.workers_img.enabled = building
        w.workers_text.enabled = building
        w.workers_text.text = "{b.monument_workers} / {b.monument_worker_slots}"
    }

    function percent_line(name, percent : int) : string {
        return (loc(178, 61).replace("[monument_name]", loc(178, name))
            .replace("[percent_complete]", "{percent}%"))
    }

    function guild_note(guild : BuildingType; no_guild, idle_guild : int; on_site : int = 0) : int {
        return (
            city_count_total_buildings(int(guild)) == 0 ? no_guild
            : city_count_active_buildings(int(guild)) == 0 && on_site == 0 ? idle_guild
            : 0
        )
    }

    function masons_note(on_site : int = 0) : int {
        return self.guild_note(BuildingType.stonemasons_guild, 14, 18, on_site)
    }

    function carpenters_note(on_site : int = 0) : int {
        return self.guild_note(BuildingType.carpenters_guild, 16, 20, on_site)
    }

    function camp_note(on_site : int = 0) : int {
        return self.guild_note(BuildingType.work_camp, 13, 17, on_site)
    }

    function peasants_note(on_site : int = 0) : int {
        return self.guild_note(BuildingType.work_camp, 13, city().floods_rising ? 51 : 17, on_site)
    }

    function delivery_note(progress : MonumentProgress; material : Resource; stockpiled, missing : int) : int {
        let needed = progress.stonemasons_waiting * 400
        return (
            needed == 0 || progress.material == 0 ? 0
            : city_resource_is_stockpiled(int(material)) ? stockpiled
            : needed > yards_stored(material) ? missing
            : 0
        )
    }

    function cut_off(entry : Tile; distance_from_entry : int) : bool {
        let blocked = entry.x >= 0 && map_citizen_grid(int2(entry.x, entry.y)) < 0
        return blocked || distance_from_entry == 0
    }
}

[window(kind=building_info_window)]
struct InfoWindowObelisk : MonumentWindow {
    function config(var ui : WindowParams) {
        ui.add_related(BuildingType.small_obelisk)
        ui.add_related(BuildingType.large_obelisk)
        self.add_frame(ui, 16)
        self.add_progress(ui)
        self.add_material(ui, "timber", Resource.timber, int2(32, 200))
        self.add_material(ui, "granite", Resource.granite, int2(180, 200))
        self.add_buttons(ui)
    }

    function work_note(b : Building) : string {
        if (b.monument_stage == -1) {
            return loc(199, 46)
        }
        let carpenters = city_count_active_buildings(int(BuildingType.carpenters_guild))
        if (b.monument_stage <= 1 && carpenters == 0 && b.monument_resource_need(Resource.timber) > 0) {
            return loc(178, 42)
        }
        if (!b.monument_needs_stonemason) {
            return loc(178, 42)
        }
        return city_count_active_buildings(int(BuildingType.stonemasons_guild)) > 0 ? loc(178, 43) : loc(199, 43)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        if (!b.has_monument) {
            return
        }
        w.warning_text.text = self.work_note(b)
        self.show_progress(b)
        self.show_material(b, "timber", Resource.timber)
        self.show_material(b, "granite", Resource.granite)
    }
}

[window(kind=building_info_window)]
struct InfoWindowMastaba : MonumentWindow {
    function config(var ui : WindowParams) {
        for (part in fixed_array(BuildingType.small_mastaba, BuildingType.small_mastaba_side,
            BuildingType.small_mastaba_wall, BuildingType.small_mastaba_entrance, BuildingType.medium_mastaba,
            BuildingType.medium_mastaba_side, BuildingType.medium_mastaba_wall, BuildingType.medium_mastaba_entrance,
            BuildingType.large_mastaba, BuildingType.large_mastaba_side, BuildingType.large_mastaba_wall,
            BuildingType.large_mastaba_entrance)) {
            ui.add_related(part)
        }
        self.add_frame(ui, 18)
        self.add_progress(ui)
        self.add_material(ui, "bricks", Resource.bricks, int2(32, 200))
        self.add_material(ui, "clay", Resource.clay, int2(32, 230))
        self.add_workers_row(ui, int2(260, 215), int2(290, 219))
        self.add_buttons(ui)
    }

    function ground_note(b : Building) : int {
        let camp = int(BuildingType.work_camp)
        return (
            city_count_total_buildings(camp) == 0 ? 13
            : city_count_active_buildings(camp) == 0 ? 15
            : b.monument_workers > 0 ? 39
            : b.tile.buildings_near(BuildingType.work_camp, 10) < 3 ? 51
            : 17
        )
    }

    function brick_note(b : Building) : int {
        let guild = int(BuildingType.bricklayers_guild)
        return (
            city_resource_is_stockpiled(int(Resource.bricks)) ? 103
            : city_count_total_buildings(guild) == 0 ? 15
            : city_count_active_buildings(guild) == 0 ? 19
            : city_resource_ready_for_using(int(Resource.bricks)) == 0 ? 27
            : b.monument_workers_onsite(FigureType.laborer) == 0 && b.monument_workers > 0 ? 114
            : 0
        )
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let done = b.monument_stage == -1
        let note = done ? 41 : b.monument_stage < 3 ? self.ground_note(b) : self.brick_note(b)
        w.warning_text.text = note > 0 ? loc(178, note) : loc(0, 0)
        self.show_progress(b)
        self.show_material(b, "bricks", Resource.bricks)
        self.show_material(b, "clay", Resource.clay)
        self.show_workers(b)
    }
}

[window(kind=building_info_window)]
struct InfoWindowAbuSimbel : MonumentWindow {
    function config(var ui : WindowParams) {
        ui.add_related(BuildingType.abu_simbel)
        self.add_frame(ui, 16)
        self.add_line(ui, "warning_text", 56)
        self.add_line(ui, "progress_text", 136)
        self.add_buttons(ui)
    }

    function stage(b : Building) : int {
        let built = b.monument_stage
        return built == -1 ? b.monument_stages : clamp(built, 0, b.monument_stages)
    }

    function status(b : Building; distance_from_entry : int) : int {
        return first_note(fixed_array(
            self.cut_off(b.monument_access_point, distance_from_entry) ? 149 : 0,
            b.monument_has_free_spot(FigureType.stonemason) ? self.masons_note() : 0,
            b.monument_has_free_spot(FigureType.carpenter) ? self.carpenters_note() : 0,
            self.stage(b) < b.monument_stages ? 141 : 142
        ))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        if (!b.has_monument) {
            return
        }
        w.warning_text.text = loc(178, self.status(b, int(b.distance_from_entry)))
        let percent = self.stage(b) * 100 / b.monument_stages
        w.progress_text.text = percent >= 100 ? "" : self.percent_line(82, percent)
    }
}
