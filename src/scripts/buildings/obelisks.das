module obelisks

require monument
require strings

struct Config {
    small_granite : int = 100
    large_granite : int = 200
}

let settings = Config()

let PROGRESS_THIRD = 33
let PROGRESS_DONE = 100
let CARVING_FROM = 2 * PROGRESS_THIRD

function raise_bay(work : int; point : int2) : WorkSpot {
    return WorkSpot(worker = FigureType.carpenter, work = work, point = point)
}

function carve(work : int; point : int2) : WorkSpot {
    return WorkSpot(worker = FigureType.stonemason, work = work, point = point)
}

let SMALL_BAYS = fixed_array(int2(29, 20), int2(91, 20), int2(29, -40), int2(91, -40))

let SMALL_STAGES = fixed_array(
    raise_bay(320, int2(66, 56)),
    raise_bay(320, int2(130, 53)),
    raise_bay(600, int2(66, 0)),
    raise_bay(600, int2(130, -2)),
    carve(580, int2(107, -70)),
    carve(580, int2(75, -78)),
    carve(520, int2(107, -16)),
    carve(520, int2(75, -7)),
    carve(340, int2(130, 53)),
    carve(340, int2(66, 56))
)

let LARGE_BAYS = fixed_array(
    int2(86, 13), int2(158, 13), int2(86, -47), int2(158, -47),
    int2(86, -107), int2(158, -107), int2(86, -167), int2(158, -167)
)

let LARGE_STAGES = fixed_array(
    raise_bay(320, int2(123, 43)),
    raise_bay(320, int2(196, 42)),
    raise_bay(610, int2(123, -15)),
    raise_bay(610, int2(196, -17)),
    raise_bay(680, int2(123, -75)),
    raise_bay(680, int2(196, -78)),
    raise_bay(750, int2(123, -136)),
    raise_bay(750, int2(196, -139)),
    carve(740, int2(163, -205)),
    carve(740, int2(134, -206)),
    carve(670, int2(163, -144)),
    carve(670, int2(134, -145)),
    carve(500, int2(163, -85)),
    carve(500, int2(134, -85)),
    carve(530, int2(163, -24)),
    carve(530, int2(134, -24)),
    carve(340, int2(196, 42)),
    carve(340, int2(123, 43))
)

function add_phases(obelisk : BuildingType; count : int) {
    for (_ in range(count)) {
        add_monument_phase(obelisk, 1)
    }
}

[on_load]
function load_obelisk_phases() {
    add_phases(BuildingType.small_obelisk, length(SMALL_STAGES))
    add_phases(BuildingType.large_obelisk, length(LARGE_STAGES))
}

function is_being_built(obelisk : BuildingType) : bool {
    var unfinished = false
    each_building(obelisk, $(var b : Building) {
        unfinished ||= int(b.monument_data().phase) != MONUMENT_FINISHED
    })
    return unfinished
}

struct Obelisk : SpotMonument {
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

    function spot_of(stage : int) : WorkSpot {
        return WorkSpot()
    }

    function first_art() : Pack {
        return Pack.obelisk_x3_a
    }

    function arts() : int {
        return 1
    }

    function bays() : int {
        return 0
    }

    function bay(index : int) : int2 {
        return int2(0)
    }

    function progress_step() : int {
        return int(float(PROGRESS_DONE - PROGRESS_THIRD) / float(self.stages()) + 0.5)
    }

    function stage_of(progress : int) : int {
        return min((progress - PROGRESS_THIRD) * self.stages() / CARVING_FROM, self.stages() - 1)
    }

    function progress() : int {
        if (self.finished()) {
            return PROGRESS_DONE
        }
        let stage = self.phase()
        var reached = PROGRESS_THIRD
        while (reached < PROGRESS_DONE && self.stage_of(reached) < stage) {
            reached += self.progress_step()
        }
        return reached
    }

    function stage_spots() : int {
        return 1
    }

    function stage_spot(index : int) : WorkSpot {
        return self.spot_of(self.stage_of(self.progress()))
    }

    function finish_stage() {
        let reached = self.progress() + self.progress_step()
        b.set_phase(reached >= PROGRESS_DONE ? MONUMENT_FINISHED : self.stage_of(reached))
        if (self.finished()) {
            send_city_message(true, "message_monument_complete", 0, b.tile)
        }
    }

    function picture(params : building_static_params; progress : int) : int {
        let carved = max(0, (progress - CARVING_FROM) * 3)
        let art = min(self.arts() * carved / PROGRESS_DONE, self.arts() - 1)
        let image = pack_image(self.pack_after(self.first_art(), art), 1, 0)
        return image > 0 ? image : params.first_image("preview")
    }

    function show_stage() {
        b.place_tiles(self.picture(b.params(), self.progress()))
    }

    function on_place_update_tiles(orientation, style : int) {
        self.show_stage()
    }

    function update_map_orientation(orientation : int) {
        self.show_stage()
    }

    function on_phase_changed(before, now : int) {
        super.on_phase_changed(before, now)
        self.show_stage()
    }

    function ladders(progress : int) : int {
        let scaffold = (progress >= CARVING_FROM ? PROGRESS_DONE - progress : progress - PROGRESS_THIRD) * 3
        return (min(scaffold, PROGRESS_DONE) * self.bays() + PROGRESS_DONE - 1) / PROGRESS_DONE
    }

    function draw_ornaments() {
        if (self.finished()) {
            return
        }
        let ladder = b.params().first_image("ladder")
        if (ladder > 0) {
            for (i in range(self.ladders(self.progress()))) {
                b.draw_ornament_tile(ladder, self.bay(i))
            }
        }
        self.draw_workers()
    }

    function ghost_preview(var p : PlannerPreview) {
        p.draw_ghost(p.pixel, self.picture(building_params(p.building_type), PROGRESS_THIRD))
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

    function spot_of(stage : int) : WorkSpot {
        return SMALL_STAGES[stage]
    }

    function arts() : int {
        return 4
    }

    function bays() : int {
        return length(SMALL_BAYS)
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

    function spot_of(stage : int) : WorkSpot {
        return LARGE_STAGES[stage]
    }

    function first_art() : Pack {
        return Pack.obelisk_x5_a
    }

    function arts() : int {
        return 6
    }

    function bays() : int {
        return length(LARGE_BAYS)
    }

    function bay(index : int) : int2 {
        return LARGE_BAYS[index]
    }
}
