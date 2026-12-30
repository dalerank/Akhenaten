module service

require building_base public

function by_workers(delays : int[5]; pct : int) : int {
    if (pct >= 100) {
        return delays[0]
    }
    if (pct >= 75) {
        return delays[1]
    }
    if (pct >= 50) {
        return delays[2]
    }
    if (pct >= 25) {
        return delays[3]
    }
    return delays[4]
}

function by_difficulty(values : int[5]) : int {
    return values[clamp(difficulty_level(), 0, 4)]
}

struct ServiceBuilding : BuildingBase {
    function ready_with(workers : int) : bool {
        b.check_labor_problem()
        if (b.has_figure(BuildingSlot.service) || !b.has_road_access) {
            return false
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        return workers > 0
    }

    function ready_to_serve() : bool {
        return self.ready_with(b.worker_percentage)
    }

    function spawn_day_passed(delay : int) : bool {
        b.figure_spawn_delay = (b.figure_spawn_delay + 1) & 0xff
        return b.figure_spawn_delay > delay
    }

    function send_service_walker(figure_type : FigureType; action : int) {
        b.figure_spawn_delay = 0
        b.create_roaming_figure(figure_type, action, BuildingSlot.service)
    }

    function spawn_service_walker(figure_type : FigureType; action : int; spawn_delays : int[5]) {
        if (self.ready_to_serve() && self.spawn_day_passed(by_workers(spawn_delays, b.worker_percentage))) {
            self.send_service_walker(figure_type, action)
        }
    }

    function spawn_halved_service_walker(figure_type : FigureType; action : int; spawn_delays : int[5]) {
        let workers = b.worker_percentage / 2
        if (self.ready_with(workers) && self.spawn_day_passed(by_workers(spawn_delays, workers))) {
            self.send_service_walker(figure_type, action)
        }
    }

    function spawn_fast_service_walker(figure_type : FigureType; action : int) {
        if (self.ready_to_serve() && self.spawn_day_passed(b.figure_spawn_timer())) {
            self.send_service_walker(figure_type, action)
        }
    }

    function spawn_stock_walker(figure_type : FigureType; resource : Resource; cost : int; spawn_delays : int[5]) {
        if (!self.ready_to_serve() || !self.spawn_day_passed(by_workers(spawn_delays, b.worker_percentage))) {
            return
        }
        if (cost > b.stored_resource(resource)) {
            return
        }
        b.consume_resource(resource, cost)
        self.send_service_walker(figure_type, int(RoamerAction.roaming))
    }

    function spawn_roamer(figure_type : FigureType; action : int) {
        if (b.common_spawn_figure_trigger(int(b.params().min_houses_coverage), BuildingSlot.service)) {
            b.create_roaming_figure(figure_type, action, BuildingSlot.service)
        }
    }
}

struct AnimatedServiceBuilding : ServiceBuilding {
    function update_graphic() {
        b.base_update_graphic()
        b.set_animation(b.play_animation ? "work" : "none")
    }
}
