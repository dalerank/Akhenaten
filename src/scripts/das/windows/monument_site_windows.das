module monument_site_windows

require monument_windows
require strings

function stages_passed(stage : int; stage_ends : int[]) : int {
    var passed = 0
    for (stage_end in stage_ends) {
        passed += stage >= stage_end ? 1 : 0
    }
    return passed
}

[window(kind=building_info_window)]
struct InfoWindowSphinx : MonumentWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.sphinx)
            self.add_frame(ui, 16)
            self.add_line(ui, "warning_text", 56)

            for (id, y in fixed_array("carpentry_text", "masonry_text"), fixed_array(136, 156)) {
                Text "{id}" {
                    pos = (32, y)
                    size = (px(27), 20)
                    font = Font.normal_black_on_light
                }
            }

            self.add_material(ui, "paint", Resource.paint, int2(32, 136))
            self.add_material(ui, "clay", Resource.clay, int2(180, 136))
            self.add_buttons(ui)
        }
    }

    function worker_note(b : Building; worker : FigureType; note : int) : int {
        return b.monument_has_free_spot(worker) && !figure_heading_to(worker, BuildingType.sphinx) ? note : 0
    }

    function carving_note(b : Building; stage : int) : int {
        return first_note(fixed_array(
            b.monument_access_point.has_terrain(TERRAIN_ROAD) ? 0 : 149,
            city_count_active_buildings(int(BuildingType.stonemasons_guild)) > 0 ? 0 : 14,
            city_count_active_buildings(int(BuildingType.carpenters_guild)) > 0 ? 0 : 16,
            self.worker_note(b, FigureType.stonemason, 18),
            self.worker_note(b, FigureType.carpenter, 20),
            stage < 7 ? 45 : stage < 13 ? 46 : 47
        ))
    }

    function show_paint(b : Building; name : string; material : Resource; painting : bool) {
        w.element("{name}_icon").enabled = painting
        w.element("{name}_text").text = painting ? "{b.monument_resource_pct(material)}%" : ""
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let progress = b.monument_progress
        let done = b.monument_stage == -1
        let carving = !done && progress.stage < 16
        w.warning_text.text = loc(178, done ? 48 : carving ? self.carving_note(b, progress.stage) : 47)
        w.carpentry_text.text = carving ? "{loc(178, 49)} {progress.carpentry_pct}% {loc(178, 0)}" : ""
        w.masonry_text.text = carving ? "{loc(178, 50)} {progress.masonry_pct}% {loc(178, 0)}" : ""
        self.show_paint(b, "paint", Resource.paint, !done && !carving)
        self.show_paint(b, "clay", Resource.clay, !done && !carving)
    }
}

struct SandstoneWindow : MonumentWindow {
    function sandstone_ready(progress : MonumentProgress) : bool {
        return yards_stored_staffed(Resource.sandstone) >= (progress.stonemasons_waiting + 1) * 5 * 80
    }

    function sandstone_note() : int {
        return city_resource_is_stockpiled(int(Resource.sandstone)) ? 100 : 24
    }
}

[window(kind=building_info_window)]
struct InfoWindowSunTemple : SandstoneWindow {
    function config(var ui : WindowParams) {
        ui.add_related(BuildingType.sun_temple)
        self.add_frame(ui, 16)
        self.add_progress(ui)
        self.add_material(ui, "sandstone", Resource.sandstone, int2(180, 200))
        self.add_buttons(ui)
    }

    function obelisk_note(b : Building; progress : MonumentProgress) : int {
        return (
            b.monument_has_free_spot(FigureType.stonemason) ? self.masons_note(progress.stonemasons)
            : b.monument_has_free_spot(FigureType.carpenter) ? self.carpenters_note(progress.carpenters)
            : 0
        )
    }

    function side_works_note(progress : MonumentProgress) : int {
        let ready = self.sandstone_ready(progress)
        return (
            progress.percent >= 100 ? 57
            : city_count_total_buildings(int(BuildingType.work_camp)) == 0 ? 13
            : city_count_total_buildings(int(BuildingType.stonemasons_guild)) == 0 ? 14
            : !progress.courtyard_done && self.camp_note(progress.laborers) > 0 ? 17
            : progress.stonemasons == progress.stonemasons_waiting && !ready ? 24
            : progress.stonemasons == 0 && !progress.walls_done ? 18
            : progress.stonemasons_waiting == 0 || !ready || progress.material == 0 ? 56
            : self.sandstone_note()
        )
    }

    function work_note(b : Building; progress : MonumentProgress) : int {
        return (
            progress.status == 2 ? first_note(fixed_array(self.carpenters_note(progress.carpenters), 54))
            : progress.status == 3 ? first_note(fixed_array(self.obelisk_note(b, progress), 55))
            : progress.status == 4 ? self.side_works_note(progress)
            : progress.status == 1 ? first_note(fixed_array(self.peasants_note(progress.laborers), 53))
            : 53
        )
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let progress = b.monument_progress
        let done = b.monument_stage == -1
        w.warning_text.text = loc(178, done ? 57 : self.work_note(b, progress))
        w.progress_text.text = done ? "" : "{clamp(progress.status, 1, 4)} / 4    {progress.percent}%"
        self.show_loads("sandstone", progress, 100, !done && progress.material_total > 0)
    }
}

[window(kind=building_info_window)]
struct InfoWindowMausoleum : SandstoneWindow {
    function config(var ui : WindowParams) {
        ui.add_related(BuildingType.mausoleum)
        self.add_frame(ui, 16, "")
        self.add_percent(ui)
        self.add_material(ui, "sandstone", Resource.sandstone, int2(180, 200))
        self.add_buttons(ui)
    }

    function first_stone_note(progress : MonumentProgress) : int {
        let ready = self.sandstone_ready(progress)
        return (
            city_count_total_buildings(int(BuildingType.work_camp)) == 0 ? 13
            : city_count_total_buildings(int(BuildingType.stonemasons_guild)) == 0 ? 14
            : progress.stonemasons == progress.stonemasons_waiting && !ready ? 24
            : progress.stonemasons == 0 ? 18
            : progress.stonemasons_waiting == 0 || !ready || progress.material == 0 ? 59
            : self.sandstone_note()
        )
    }

    function ground_note(progress : MonumentProgress) : int {
        return (
            progress.rough_parts == 0 ? 59
            : city_count_total_buildings(int(BuildingType.work_camp)) == 0 ? 13
            : progress.laborers == 0 ? 17
            : 59
        )
    }

    function blocks_note(progress : MonumentProgress) : int {
        let ready = self.sandstone_ready(progress)
        return (
            progress.percent >= 100 ? 60
            : progress.material == 0 ? self.ground_note(progress)
            : city_count_total_buildings(int(BuildingType.work_camp)) == 0 ? 13
            : city_count_total_buildings(int(BuildingType.stonemasons_guild)) == 0 ? 14
            : progress.blocks_left != 0 ? 97
            : progress.stonemasons == progress.stonemasons_waiting && !ready ? 24
            : progress.stonemasons == 0 ? 18
            : progress.stonemasons_waiting != 0 && ready ? 24
            : 59
        )
    }

    function work_note(progress : MonumentProgress) : int {
        return (
            progress.status == 1 ? first_note(fixed_array(self.peasants_note(progress.laborers), 58))
            : progress.status == 2 ? self.first_stone_note(progress)
            : self.blocks_note(progress)
        )
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let progress = b.monument_progress
        let done = b.monument_stage == -1
        w.title.text = loc(198, 25 + b.monument_variant % 3)
        w.warning_text.text = loc(178, done ? 60 : self.work_note(progress))
        w.progress_text.text = loc(199, done ? 54 : 53)
        w.progress_pct.text = done ? "" : "{progress.percent}%"
        self.show_loads("sandstone", progress, 400, !done)
    }
}

[window(kind=building_info_window)]
struct InfoWindowCaesareum : MonumentWindow {
    function config(var ui : WindowParams) {
        ui.add_related(BuildingType.caesareum)
        self.add_frame(ui, 18)
        for (id, y in fixed_array("warning_text", "percent_text", "marble_text", "granite_text"),
            fixed_array(56, 136, 160, 204)) {
            self.add_line(ui, id, y)
        }
        self.add_buttons(ui)
    }

    function stage_note(stage : int) : int {
        return 122 + stages_passed(stage, fixed_array(0, 1, 6, 9, 12, 14, 17, 18, 19))
    }

    function work_note(b : Building; progress : MonumentProgress; distance_from_entry : int) : int {
        return first_note(fixed_array(
            self.cut_off(b.road_access, distance_from_entry) ? 149 : 0,
            progress.material_kind == int(Resource.granite) ? self.delivery_note(progress, Resource.granite, 102, 25)
            : self.delivery_note(progress, Resource.marble, 101, 26),
            self.camp_note(progress.laborers),
            b.monument_has_free_spot(FigureType.stonemason) ? self.masons_note(progress.stonemasons) : 0,
            b.monument_has_free_spot(FigureType.carpenter) ? self.carpenters_note(progress.carpenters) : 0,
            self.stage_note(progress.stage)
        ))
    }

    function remainder_line(amount, loads, material_text : int) : string {
        return (loc(178, 68).replace("[monument_name]", loc(178, 87))
            .replace("[quantity_needed_remainder_main]", "{amount} {loc(178, material_text)}")
            .replace("[number_loads_remainder_main]", "{loads} {loc(8, loads != 1 ? 55 : 54)}"))
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let progress = b.monument_progress
        let left = progress.percent >= 100 ? 0 : progress.material
        let granite = min(left, 800)
        w.warning_text.text = loc(178, self.work_note(b, progress, int(b.distance_from_entry)))
        w.percent_text.text = progress.percent >= 100 ? "" : self.percent_line(87, progress.percent)
        w.marble_text.text = left > 800 ? self.remainder_line(left / 100, left / 400, 95) : ""
        w.granite_text.text = granite > 0 ? self.remainder_line(granite / 100, granite / 400, 92) : ""
    }
}

[window(kind=building_info_window)]
struct InfoWindowAlexandriaLibrary : MonumentWindow {
    function config(var ui : WindowParams) {
        ui.add_related(BuildingType.alexandria_library)
        self.add_frame(ui, 18)
        self.add_percent(ui)
        self.add_material(ui, "marble", Resource.marble, int2(32, 200), 10)
        self.add_material(ui, "copper", Resource.copper, int2(268, 200), 10)
        self.add_buttons(ui)
    }

    function work_text(b : Building; progress : MonumentProgress) : string {
        let copper = progress.material_kind == int(Resource.copper)
        let masons = city_count_active_buildings(int(BuildingType.stonemasons_guild)) > 0
        let carpenters = city_count_active_buildings(int(BuildingType.carpenters_guild)) > 0
        if (progress.stage < 2 && city_count_active_buildings(int(BuildingType.work_camp)) == 0) {
            return loc(199, 59)
        }
        return loc(178,
            progress.stage < 3 ? 114
            : progress.carpenters > 0 && !carpenters ? 16
            : !masons && (copper || b.monument_needs_stonemason) ? 14
            : 114 + stages_passed(progress.stage, fixed_array(3, 6, 9, 12, 16, 20))
        )
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let progress = b.monument_progress
        let done = b.monument_stage == -1
        let copper = progress.material_kind == int(Resource.copper)
        let building = !done && progress.stage >= 3
        w.warning_text.text = done ? loc(178, 121) : self.work_text(b, progress)
        w.progress_text.text = loc(199, done ? 62 : 61)
        w.progress_pct.text = done ? "" : "{progress.percent}%"
        self.show_loads("marble", progress, 400, building && !copper)
        self.show_loads("copper", progress, 400, building && copper)
    }
}

[window(kind=building_info_window)]
struct InfoWindowPharosLighthouse : MonumentWindow {
    function config(var ui : WindowParams) {
        ui.add_related(BuildingType.pharos_lighthouse)
        self.add_frame(ui, 16)
        self.add_percent(ui)
        self.add_material(ui, "marble", Resource.marble, int2(32, 200))
        self.add_buttons(ui)
    }

    function work_note(b : Building; progress : MonumentProgress) : int {
        let masons = b.monument_has_free_spot(FigureType.stonemason)
        return first_note(fixed_array(
            progress.stage >= 9 ? 140 : 0,
            self.delivery_note(progress, Resource.marble, 101, 26),
            masons ? self.peasants_note() : 0,
            masons ? self.masons_note(progress.stonemasons) : 0,
            b.monument_has_free_spot(FigureType.carpenter) ? self.carpenters_note(progress.carpenters) : 0,
            progress.stage_text
        ))
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let progress = b.monument_progress
        let done = progress.percent >= 100
        w.warning_text.text = loc(178, self.work_note(b, progress))
        w.progress_text.text = loc(199, done ? 70 : 69)
        w.progress_pct.text = done ? "" : "{progress.percent}%"
        self.show_loads("marble", progress, 100, !done)
    }
}

[window(kind=building_info_window)]
struct InfoWindowRoyalTomb : MonumentWindow {
    function config(var ui : WindowParams) {
        for (tomb in fixed_array(BuildingType.small_royal_tomb, BuildingType.medium_royal_tomb,
            BuildingType.large_royal_tomb, BuildingType.grand_royal_tomb)) {
            ui.add_related(tomb)
        }
        self.add_frame(ui, 16)
        for (id, y in fixed_array("lamps_text", "warning_text", "progress_text"), fixed_array(60, 84, 180)) {
            self.add_line(ui, id, y)
        }
        self.add_buttons(ui)
    }

    function work_note(progress : MonumentProgress) : int {
        return first_note(fixed_array(
            self.camp_note(progress.laborers),
            progress.dark ? 143 : 0,
            progress.wants_stonemason ? self.masons_note(progress.stonemasons) : 0,
            progress.wants_artisan ? self.guild_note(BuildingType.artisans_guild, 105, 106, progress.artisans) : 0,
            144
        ))
    }

    function entrance_blocked(entry : Tile) : bool {
        return entry.x < 0 || map_citizen_grid(int2(entry.x, entry.y)) < 0
    }

    function note(b : Building; progress : MonumentProgress) : int {
        return (
            progress.preexisting ? 146
            : progress.percent >= 100 ? (progress.goals_reached ? 146 : 145)
            : self.entrance_blocked(b.monument_access_point) ? 148
            : self.work_note(progress)
        )
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let progress = b.monument_progress
        w.lamps_text.text = "{loc(178, 147)} {progress.lamps} {loc(8, progress.lamps == 1 ? 10 : 11)}"
        w.warning_text.text = loc(178, self.note(b, progress))
        w.progress_text.text = (
            progress.preexisting || progress.percent >= 100 ? ""
            : self.percent_line(83 + progress.tomb_size, progress.percent)
        )
    }
}
