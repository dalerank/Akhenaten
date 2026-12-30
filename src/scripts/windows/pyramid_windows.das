module pyramid_windows

require monument_windows

struct PyramidWindow : MonumentWindow {
    core : Resource = Resource.stone
    cased : bool = true
    done_text : int2 = int2(178, 38)
    site_note : int = 30
    polish_note : int = 32
    rising_note : int = 31
    core_stockpiled_note : int = 98
    core_missing_note : int = 22

    function add_pyramid(var ui : WindowParams) {
        self.add_frame(ui, 18)
        self.add_progress(ui)
        self.add_material(ui, "core", self.core, int2(32, 200), 12)
        self.add_material(ui, "limestone", Resource.limestone, int2(180, 200), 12)
        self.add_material(ui, "timber", Resource.timber, int2(32, 230), 12)
        self.add_workers_row(ui, int2(182, 226), int2(218, 234))
        self.add_buttons(ui)
    }

    function crew_note() : int {
        return self.cased ? self.masons_note() : 0
    }

    function stockpile_note(material : Resource; note : int) : int {
        return city_resource_is_stockpiled(int(material)) ? note : 0
    }

    function shortage_note(b : Building; material : Resource; note : int) : int {
        let short = b.monument_resource_need(material) > 0 && city_resource_ready_for_using(int(material)) == 0
        return short ? note : 0
    }

    function blocks_note(b : Building) : int {
        return first_note(fixed_array(
            self.crew_note(),
            b.monument_stage >= 3 ? self.carpenters_note() : 0,
            self.stockpile_note(self.core, self.core_stockpiled_note),
            self.cased ? self.stockpile_note(Resource.limestone, 99) : 0,
            self.shortage_note(b, self.core, self.core_missing_note),
            self.cased ? self.shortage_note(b, Resource.limestone, 23) : 0,
            self.shortage_note(b, Resource.timber, 28),
            self.rising_note
        ))
    }

    function work_note(b : Building) : int {
        return (
            b.monument_stage < 2 ? first_note(fixed_array(self.camp_note(), self.site_note))
            : b.monument_polishing ? self.polish_note
            : self.blocks_note(b)
        )
    }

    function init(bid : int) {
        let b & = get_building(building_main_id(bid))
        if (!b.has_monument) {
            return
        }
        let done = b.monument_stage == -1
        w.warning_text.text = done ? loc(self.done_text.x, self.done_text.y) : loc(178, self.work_note(b))
        w.progress_text.text = (
            done ? ""
            : "{b.monument_stage} / {max(0, b.monument_stages - 1)}    {b.monument_material_pct}%"
        )
        self.show_material(b, "core", self.core)
        self.show_material(b, "limestone", Resource.limestone)
        self.show_material(b, "timber", Resource.timber)
        self.show_workers(b)
    }
}

[window(kind=building_info_window)]
struct InfoWindowPyramid : PyramidWindow {
    function config(var ui : WindowParams) {
        for (part in fixed_array(BuildingType.small_pyramid, BuildingType.small_pyramid_corner,
            BuildingType.small_pyramid_wall, BuildingType.small_pyramid_cone, BuildingType.medium_pyramid,
            BuildingType.medium_pyramid_corner, BuildingType.medium_pyramid_wall, BuildingType.medium_pyramid_cone,
            BuildingType.large_pyramid, BuildingType.large_pyramid_corner, BuildingType.large_pyramid_wall,
            BuildingType.large_pyramid_cone, BuildingType.pyramid_complex, BuildingType.grand_pyramid_complex)) {
            ui.add_related(part)
        }
        self.add_pyramid(ui)
    }
}

[window(kind=building_info_window)]
struct InfoWindowSteppedPyramid : PyramidWindow {
    override cased = false
    override site_note = 36
    override rising_note = 37

    function config(var ui : WindowParams) {
        for (part in fixed_array(BuildingType.small_stepped_pyramid, BuildingType.small_stepped_pyramid_corner,
            BuildingType.small_stepped_pyramid_wall, BuildingType.medium_stepped_pyramid,
            BuildingType.medium_stepped_pyramid_corner, BuildingType.medium_stepped_pyramid_wall,
            BuildingType.large_stepped_pyramid, BuildingType.large_stepped_pyramid_corner,
            BuildingType.large_stepped_pyramid_wall, BuildingType.stepped_pyramid_complex,
            BuildingType.grand_stepped_pyramid_complex, BuildingType.small_bent_pyramid,
            BuildingType.small_bent_pyramid_corner, BuildingType.small_bent_pyramid_wall,
            BuildingType.medium_bent_pyramid, BuildingType.medium_bent_pyramid_corner,
            BuildingType.medium_bent_pyramid_wall)) {
            ui.add_related(part)
        }
        self.add_pyramid(ui)
    }
}

[window(kind=building_info_window)]
struct InfoWindowMudbrickPyramid : PyramidWindow {
    override core = Resource.bricks
    override done_text = int2(199, 22)
    override site_note = 33
    override polish_note = 35
    override rising_note = 34
    override core_stockpiled_note = 103
    override core_missing_note = 27

    function config(var ui : WindowParams) {
        for (part in fixed_array(BuildingType.small_mudbrick_pyramid, BuildingType.small_mudbrick_pyramid_corner,
            BuildingType.small_mudbrick_pyramid_wall, BuildingType.small_mudbrick_pyramid_cone,
            BuildingType.medium_mudbrick_pyramid, BuildingType.medium_mudbrick_pyramid_corner,
            BuildingType.medium_mudbrick_pyramid_wall, BuildingType.medium_mudbrick_pyramid_cone,
            BuildingType.large_mudbrick_pyramid, BuildingType.large_mudbrick_pyramid_corner,
            BuildingType.large_mudbrick_pyramid_wall, BuildingType.large_mudbrick_pyramid_cone,
            BuildingType.mudbrick_pyramid_complex, BuildingType.grand_mudbrick_pyramid_complex)) {
            ui.add_related(part)
        }
        self.add_pyramid(ui)
    }

    function crew_note() : int {
        return first_note(fixed_array(
            self.guild_note(BuildingType.bricklayers_guild, 15, 19),
            self.masons_note()
        ))
    }
}
