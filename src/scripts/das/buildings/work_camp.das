module work_camp

require building_base
require building_config

struct Config {
    search_radius : int = 100
    max_distance_sq : int = 9999
}

let settings = Config()

struct Destination {
    target : Building?
    mason_id : int
}

[building(type=work_camp)]
struct WorkCamp : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 77)
            animations.base = Anim(pack = Pack.general, id = 77)
            animations.work = Anim(pos = int2(25, -12), pack = Pack.general, id = 77, offset = 1, max_frames = 19, can_reverse = true, duration = 3)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            labor_category = LaborCategory.industry_commerce
            meta.text_id = 179
            meta.help_link = "message_work_camp_history"
            info_sound = "Wavs/eng_r.wav"
            building_size = 2
            cost.set(12, 20, 40, 80, 120)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(20)
            fire_risk.set(4)
            damage_risk.set(2)
            flags.keeps_visitor_paths = true
        }
    }

    function nearest_monument(bricklayer : bool) : Destination {
        var best : Destination
        var best_distance = settings.max_distance_sq
        var index = 0
        while (true) {
            var monument = monument_in_radius(b.tile, settings.search_radius, index)
            if (monument == null) {
                break
            }
            index++
            let leveled = monument.monument_phase >= 2
            if (leveled != bricklayer || (!bricklayer && !(*monument).monument_needs_workers())) {
                continue
            }
            let mason_id = bricklayer ? (*monument).monument_waiting_mason() : 0
            if (bricklayer && mason_id == 0) {
                continue
            }
            let distance = b.tile.distance_sq(monument.tile)
            if (distance < best_distance) {
                best_distance = distance
                best.target = monument
                best.mason_id = mason_id
            }
        }
        return best
    }

    function find_destination() : Destination {
        var destination : Destination
        destination.target = b.work_camp_nearest_farm()
        if (destination.target == null) {
            destination = self.nearest_monument(false)
        }
        if (destination.target == null) {
            destination = self.nearest_monument(true)
        }
        return destination
    }

    function spawn_with_destination() {
        var destination = self.find_destination()
        if (destination.target == null) {
            return
        }
        var laborer = b.create_figure_with_destination(FigureType.laborer, *destination.target, LABORER_GOING_OUT, BuildingSlot.service)
        if (laborer == null) {
            return
        }
        b.spawned_worker_this_month = true
        (*destination.target).add_workers(*laborer)
        if (destination.mason_id != 0) {
            (*laborer).assign_brick_delivery(*destination.target, destination.mason_id)
        }
    }

    function spawn_figure() {
        if (!game_feature("gameplay_change_work_camp_destination_at_spawn")) {
            b.work_camp_spawn_laborer()
            return
        }
        if (!b.common_spawn_figure_trigger(int(b.params().min_houses_coverage), BuildingSlot.service)) {
            return
        }
        if (game_feature("gameplay_change_work_camp_one_worker_per_month") && b.spawned_worker_this_month) {
            return
        }
        self.spawn_with_destination()
    }

    function update_month() {
        b.base_update_month()
        b.spawned_worker_this_month = false
    }

    function update_graphic() {
        b.base_update_graphic()
        b.set_animation(b.play_animation ? "work" : "none")
    }
}
