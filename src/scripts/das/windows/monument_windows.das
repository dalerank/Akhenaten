module monument_windows

require building_info_window
require strings

struct MonumentWindow : BuildingInfoWindow {
    function add_frame(var p : WindowParams; height : int) {
        p.add("background", OuterPanel(size = int2(29, height)))
        p.add("title", Text(pos = int2(0, 16), text = "$\{building.name\}", size = int2(px(29), 20),
            font = Font.large_black_on_light, align = "center"))
    }

    function add_progress(var p : WindowParams) {
        p.add("subtitle", Text(pos = int2(32, 46), text = "$\{text.12\}", size = int2(px(27), -1), wrap = px(27),
            font = Font.normal_black_on_light, multiline = true))
        p.add("progress_text", Text(pos = int2(32, 66), size = int2(px(27), 20), font = Font.normal_black_on_light))
        p.add("warning_text", Text(pos = int2(32, 96), size = int2(px(27), -1), wrap = px(27), multiline = true,
            font = Font.normal_black_on_light))
    }

    function add_material(var p : WindowParams; name : string; material : Resource; pos : int2) {
        p.add("{name}_icon", ResourceIcon(pos = pos, resource = material))
        p.add("{name}_text", Text(pos = pos + int2(38, 4), size = int2(px(15), 20),
            font = Font.normal_black_on_light))
    }

    function add_buttons(var p : WindowParams) {
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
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
}

[window(kind=building_info_window)]
struct InfoWindowObelisk : MonumentWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.small_obelisk)
        p.add_related(BuildingType.large_obelisk)
        self.add_frame(p, 16)
        self.add_progress(p)
        self.add_material(p, "timber", Resource.timber, int2(32, 200))
        self.add_material(p, "granite", Resource.granite, int2(180, 200))
        self.add_buttons(p)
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
    function config(var p : WindowParams) {
        for (part in fixed_array(BuildingType.small_mastaba, BuildingType.small_mastaba_side,
            BuildingType.small_mastaba_wall, BuildingType.small_mastaba_entrance, BuildingType.medium_mastaba,
            BuildingType.medium_mastaba_side, BuildingType.medium_mastaba_wall, BuildingType.medium_mastaba_entrance,
            BuildingType.large_mastaba, BuildingType.large_mastaba_side, BuildingType.large_mastaba_wall,
            BuildingType.large_mastaba_entrance)) {
            p.add_related(part)
        }
        self.add_frame(p, 18)
        self.add_progress(p)
        self.add_material(p, "bricks", Resource.bricks, int2(32, 200))
        self.add_material(p, "clay", Resource.clay, int2(32, 230))
        p.add("workers_img", Image(pack = Pack.general, id = 134, offset = 14, pos = int2(260, 215)))
        p.add("workers_text", Text(pos = int2(290, 219), size = int2(px(10), 20), font = Font.normal_black_on_light))
        self.add_buttons(p)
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
        w.workers_text.text = done ? "" : "{b.monument_workers} / {b.monument_worker_slots}"
    }
}

[window(kind=building_info_window)]
struct InfoWindowAbuSimbel : MonumentWindow {
    function config(var p : WindowParams) {
        p.add_related(BuildingType.abu_simbel)
        self.add_frame(p, 16)
        for (id, y in fixed_array("warning_text", "progress_text"), fixed_array(56, 136)) {
            p.add(id, Text(pos = int2(32, y), size = int2(px(27), -1), wrap = px(27), multiline = true,
                font = Font.normal_black_on_light))
        }
        self.add_buttons(p)
    }

    function guild_note(b : Building; worker : FigureType; guild : BuildingType; no_guild, idle_guild : int) : int {
        return (
            !b.monument_has_free_spot(worker) ? 0
            : city_count_total_buildings(int(guild)) == 0 ? no_guild
            : city_count_active_buildings(int(guild)) == 0 ? idle_guild
            : 0
        )
    }

    function stage(b : Building) : int {
        let built = b.monument_stage
        return built == -1 ? b.monument_stages : clamp(built, 0, b.monument_stages)
    }

    function status(b : Building; distance_from_entry : int) : int {
        let entry = b.monument_access_point
        if (map_citizen_grid(int2(entry.x, entry.y)) < 0 || distance_from_entry == 0) {
            return 149
        }
        let masons = self.guild_note(b, FigureType.stonemason, BuildingType.stonemasons_guild, 14, 18)
        let carpenters = self.guild_note(b, FigureType.carpenter, BuildingType.carpenters_guild, 16, 20)
        return (
            masons > 0 ? masons
            : carpenters > 0 ? carpenters
            : self.stage(b) < b.monument_stages ? 141
            : 142
        )
    }

    function init(bid : int) {
        let b & = get_building(bid)
        if (!b.has_monument) {
            return
        }
        w.warning_text.text = loc(178, self.status(b, int(b.distance_from_entry)))
        let percent = self.stage(b) * 100 / b.monument_stages
        w.progress_text.text = (
            percent >= 100 ? ""
            : loc(178, 61).replace("[monument_name]", loc(178, 82)).replace("[percent_complete]", "{percent}%")
        )
    }
}
