module obelisks

require monument
require strings

struct Config {
    small_granite : int = 100
    large_granite : int = 200
    bay_timber : int = 200
    idle_ticks : int = TICKS_IN_DAY * 2
}

let settings = Config()

struct Stage {
    worker : FigureType = FigureType.none
    art : Pack
    ladders : int
    ticks : int
    point : int2
}

function raise_bay(bay : int; art : Pack; ticks : int; point : int2) : Stage {
    return Stage(worker = FigureType.carpenter, art = art, ladders = bay + 1, ticks = ticks, point = point)
}

function carve(bays_left : int; art : Pack; ticks : int; point : int2) : Stage {
    return Stage(worker = FigureType.stonemason, art = art, ladders = bays_left, ticks = ticks, point = point)
}

let SMALL_BAYS = fixed_array(int2(30, 10), int2(85, 10), int2(30, -50), int2(85, -50))

let SMALL_STAGES = fixed_array(
    raise_bay(0, Pack.obelisk_x3_a, 320, int2(30, 40)),
    raise_bay(1, Pack.obelisk_x3_a, 320, int2(120, -20)),
    raise_bay(2, Pack.obelisk_x3_a, 600, int2(160, 40)),
    raise_bay(3, Pack.obelisk_x3_a, 600, int2(70, -84)),
    carve(4, Pack.obelisk_x3_a, 580, int2(70, -84)),
    carve(4, Pack.obelisk_x3_a, 580, int2(120, -84)),
    carve(2, Pack.obelisk_x3_b, 520, int2(70, -24)),
    carve(2, Pack.obelisk_x3_b, 520, int2(120, -24)),
    carve(1, Pack.obelisk_x3_c, 340, int2(120, 0)),
    carve(0, Pack.obelisk_x3_d, 340, int2(70, 0))
)

let LARGE_BAYS = fixed_array(
    int2(86, 13), int2(158, 13), int2(86, -47), int2(158, -47),
    int2(86, -107), int2(158, -107), int2(86, -167), int2(158, -167)
)

let LARGE_STAGES = fixed_array(
    raise_bay(0, Pack.obelisk_x5_a, 320, LARGE_BAYS[0]),
    raise_bay(1, Pack.obelisk_x5_a, 320, LARGE_BAYS[1]),
    raise_bay(2, Pack.obelisk_x5_a, 610, LARGE_BAYS[2]),
    raise_bay(3, Pack.obelisk_x5_a, 610, LARGE_BAYS[3]),
    raise_bay(4, Pack.obelisk_x5_a, 680, LARGE_BAYS[4]),
    raise_bay(5, Pack.obelisk_x5_a, 680, LARGE_BAYS[5]),
    raise_bay(6, Pack.obelisk_x5_a, 750, LARGE_BAYS[6]),
    raise_bay(7, Pack.obelisk_x5_a, 750, LARGE_BAYS[7]),
    carve(8, Pack.obelisk_x5_a, 740, int2(158, -167)),
    carve(8, Pack.obelisk_x5_a, 740, int2(86, -167)),
    carve(7, Pack.obelisk_x5_b, 670, int2(158, -167)),
    carve(6, Pack.obelisk_x5_b, 670, int2(86, -167)),
    carve(5, Pack.obelisk_x5_c, 500, int2(158, -107)),
    carve(4, Pack.obelisk_x5_d, 500, int2(86, -107)),
    carve(3, Pack.obelisk_x5_e, 530, int2(158, -47)),
    carve(2, Pack.obelisk_x5_e, 530, int2(86, -47)),
    carve(1, Pack.obelisk_x5_f, 340, int2(158, 13)),
    carve(0, Pack.obelisk_x5_f, 340, int2(122, 13))
)

function add_phases(obelisk : BuildingType; stages) {
    for (stage in stages) {
        add_monument_phase(obelisk, 1, timber = stage.worker == FigureType.carpenter ? settings.bay_timber : 0)
    }
}

[on_load]
function load_obelisk_phases() {
    add_phases(BuildingType.small_obelisk, SMALL_STAGES)
    add_phases(BuildingType.large_obelisk, LARGE_STAGES)
}

function is_being_built(obelisk : BuildingType) : bool {
    var unfinished = false
    each_building(obelisk, $(var b : Building) {
        unfinished ||= int(b.monument_data().phase) != MONUMENT_FINISHED
    })
    return unfinished
}

struct Obelisk : Monument {
    function obelisk_config(var p : building_static_params) {
        self.monument_config(p, "message_building_obelisk")
        p {
            carpenter_anim = "work_wall"

            animations {
                Anim ladder { pack = Pack.obelisk_extra; id = 1 }
            }
        }
    }

    function stages() : int {
        return 0
    }

    function stage_at(phase : int) : Stage {
        return Stage()
    }

    function bay(index : int) : int2 {
        return int2(0)
    }

    function phase() : int {
        return int(b.monument_data().phase)
    }

    function finished() : bool {
        return self.phase() == MONUMENT_FINISHED
    }

    function current_stage() : Stage {
        let now = self.phase()
        return now >= 0 && now < self.stages() ? self.stage_at(now) : Stage(ticks = settings.idle_ticks)
    }

    function picture(params : building_static_params; phase : int) : int {
        let last = self.stages() - 1
        let image = pack_image(self.stage_at(phase >= 0 && phase < last ? phase : last).art, 1, 0)
        return image > 0 ? image : params.first_image("preview")
    }

    function show_stage() {
        b.place_tiles(self.picture(b.params(), self.phase()))
    }

    function on_place_update_tiles(orientation, style : int) {
        self.show_stage()
    }

    function update_map_orientation(orientation : int) {
        self.show_stage()
    }

    function on_phase_changed(before, now : int) {
        self.show_stage()
    }

    function update_day() {
        b.base_update_day()
        var site = b.monument_data()
        site.carpenter_works = uint16(0)
        site.stonemason_works = uint16(0)
        if (!self.finished()) {
            b.drop_dead_workers()
        }
    }

    function needs_worker(kind : int) : bool {
        if (self.finished()) {
            return false
        }
        if (kind == int(FigureType.carpenter)) {
            b.drop_dead_workers()
        }
        if (int(self.current_stage().worker) != kind) {
            return false
        }
        return kind == int(FigureType.stonemason) || self.needs_scaffold()
    }

    function needs_scaffold() : bool {
        return self.lacks_timber() && !b.has_live_worker(FigureType.carpenter) && b.has_free_worker_slot()
    }

    function lacks_timber() : bool {
        return int(b.monument_data().resources_pct[int(Resource.timber)]) < 100
    }

    function work_tick(worker : int) : bool {
        var f & = unsafe(get_figure(worker))
        var site = b.monument_data()
        if (f.figure_type == FigureType.carpenter) {
            site.carpenter_works = uint16(worker)
        } else {
            site.stonemason_works = uint16(worker)
        }

        let stage = self.current_stage()
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= stage.ticks) {
            return false
        }
        if (stage.worker == f.figure_type) {
            self.finish_stage(stage)
        }
        return true
    }

    function finish_stage(stage : Stage) {
        if (stage.worker == FigureType.carpenter) {
            if (!self.lacks_timber()) {
                return
            }
            b.deliver_resource(Resource.timber, settings.bay_timber)
        }
        b.advance_phase()
        if (self.finished()) {
            send_city_message(true, "message_monument_complete", 0, b.tile)
        }
    }

    function draw_ornaments() {
        if (self.finished()) {
            return
        }
        let stage = self.current_stage()
        let ladder = b.params().first_image("ladder")
        if (ladder > 0) {
            for (i in range(stage.ladders)) {
                b.draw_ornament_tile(ladder, self.bay(i))
            }
        }
        if (stage.worker == FigureType.carpenter) {
            self.draw_worker(int(b.monument_data().carpenter_works), stage.point)
        } elif (stage.worker == FigureType.stonemason) {
            self.draw_worker(int(b.monument_data().stonemason_works), stage.point)
        }
    }

    function draw_worker(worker : int; point : int2) {
        if (worker == 0) {
            return
        }
        let f & = get_figure(worker)
        if (f.alive && int(f.main_image_id) > 0) {
            b.draw_ornament_sprite(int(f.main_image_id), point)
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        p.draw_ghost(p.pixel, self.picture(building_params(p.building_type), 0))
    }

    function granite_need(obelisk : BuildingType) : int {
        return obelisk == BuildingType.large_obelisk ? settings.large_granite : settings.small_granite
    }

    function lacks_granite(obelisk : BuildingType) : bool {
        return yards_stored_staffed(Resource.granite) < self.granite_need(obelisk)
    }

    function granite_warning(obelisk : BuildingType) : string {
        let warning = loc(19, obelisk == BuildingType.large_obelisk ? 84 : 83)
        return warning.replace("%d", "{self.granite_need(obelisk)}")
    }

    function can_place(var p : PlannerPreview) {
        if (p.state != CAN_PLACE && p.state != CAN_NOT_BUT_GREEN) {
            return
        }
        if (has_unfinished_monument(BuildingType.small_obelisk) || has_unfinished_monument(BuildingType.large_obelisk)) {
            p.set_warning("#only_one_obelisk_at_a_time")
            p.state = CAN_NOT_PLACE
            return
        }
        if (self.lacks_granite(p.building_type)) {
            p.set_warning(self.granite_warning(p.building_type))
            p.state = CAN_NOT_BUT_GREEN
        }
    }

    function finalize_check(var p : PlannerPreview) {
        if (p.state != CAN_PLACE) {
            return
        }
        if (is_being_built(BuildingType.small_obelisk) || is_being_built(BuildingType.large_obelisk)) {
            p.set_warning("#only_one_obelisk_at_a_time")
            p.state = CAN_NOT_PLACE
            return
        }
        if (self.lacks_granite(p.building_type)) {
            let warning = self.granite_warning(p.building_type)
            p.set_warning(warning)
            send_city_warning_text(warning)
            p.state = CAN_NOT_PLACE
        }
    }

    function on_place_checks() {
        b.base_on_place_checks()
        remove_from_staffed_yards(Resource.granite, self.granite_need(b.building_type))
    }
}

[building(type=small_obelisk)]
struct SmallObelisk : Obelisk {
    function config(var p : building_static_params) {
        self.obelisk_config(p)
        p {
            building_size = 3
            cost = (1500, 2000, 2500, 3500, 5000)
            info_title_id = "#building_small_obelisk"

            animations {
                Anim preview { pack = Pack.obelisk_x3_a; id = 1 }
            }
        }
    }

    function stages() : int {
        return length(SMALL_STAGES)
    }

    function stage_at(phase : int) : Stage {
        return SMALL_STAGES[phase]
    }

    function bay(index : int) : int2 {
        return SMALL_BAYS[index]
    }
}

[building(type=large_obelisk)]
struct LargeObelisk : Obelisk {
    function config(var p : building_static_params) {
        self.obelisk_config(p)
        p {
            building_size = 5
            cost = (3000, 4000, 5000, 7000, 10000)
            info_title_id = "#building_large_obelisk"

            animations {
                Anim preview { pack = Pack.obelisk_x5_a; id = 1 }
            }
        }
    }

    function stages() : int {
        return length(LARGE_STAGES)
    }

    function stage_at(phase : int) : Stage {
        return LARGE_STAGES[phase]
    }

    function bay(index : int) : int2 {
        return LARGE_BAYS[index]
    }
}
