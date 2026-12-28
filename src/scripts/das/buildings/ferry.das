module ferry

require service
require waterside

struct Config {
    docking_offset : int = 2
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, -1)
}

let settings = Config()

[building(type=ferry)]
struct Ferry : Waterside {
    function config(var p : building_static_params) {
        self.waterside_config(p)
        p {
            building_size = 2
            cost = (8, 15, 30, 50, 100)
            laborers = 5
            fire_risk = 0
            damage_risk = 2
            labor_category = LaborCategory.government
            fire_proof = true

            meta { text_id = 159; help_link = "message_game_concept_water_crossings" }
            flags { is_water_crossing = true; is_infrastructure = true }
            desirability { value = -5; step = 2; step_size = 2; radius = 4 }
            planner_update_rule { ferries = true }

            animations {
                Anim preview { pack = Pack.terrain; id = 23 }
                Anim base { pack = Pack.terrain; id = 23 }
                Anim work { pack = Pack.terrain; id = 23 }
                Anim minimap { pack = Pack.general; id = 149; offset = 210 }
            }

            ferry {
                dock_wait_ticks_min = 80
                dock_wait_ticks_max = 220
                route_max_length = 40
                route_fan_half_width = 5
            }
        }
    }

    function on_create(orientation : int) {
        b.orientation = orientation
        b.queue_reset()
        b.linked_ferry = FERRY_LINK_UNKNOWN
    }

    function on_place_update_tiles(orientation, style : int) {
        let image = b.params().first_image("base") + orientation
        b.place_water_tiles(image)
        b.place_tiles(image, TERRAIN_BUILDING | TERRAIN_ROAD | TERRAIN_FERRY_ROUTE)
    }

    function update_map_orientation(orientation : int) {
        b.place_water_tiles(b.params().first_image("base") + view_orientation(b.orientation))
    }

    function send_queue_away() {
        while (b.queue_size > 0) {
            var walker & = unsafe(figure_record(b.queue_pop()))
            if (walker.alive && int(walker.action_state) == walker.ferry_wait_action) {
                walker.action_state = int16(walker.action_before_attack)
                walker.route_remove()
            }
        }
        b.queue_reset()
    }

    function on_destroy() {
        self.send_queue_away()
        if (b.linked_ferry > 0) {
            var other & = unsafe(get_building(b.linked_ferry))
            other.linked_ferry = FERRY_LINK_NONE
        }
        b.base_on_destroy()
    }

    function update_month() {
        b.base_update_month()
        b.update_docking_points(settings.docking_offset)
    }

    function launch_boat() {
        let dock = b.ferry_dock_tile()
        if (!dock.valid || (dock.raw_terrain & TERRAIN_WATER) == 0) {
            return
        }
        var boat = figure_create(FigureType.ferry_boat, dock, DIR_BOTTOM_LEFT)
        boat.action_state = int16(int(FerryBoatAction.created))
        boat.set_home(*b)
        b.fill_slot(BuildingSlot.boat, *boat)
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.has_road_access) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        if (b.num_workers <= 0) {
            self.send_queue_away()
            return
        }
        if (b.ferry_partner() == null || b.worker_percentage < 1) {
            return
        }
        b.figure_spawn_delay = b.figure_spawn_delay + 1
        if (b.figure_spawn_delay <= by_workers(settings.spawn_delays, b.worker_percentage)) {
            return
        }
        b.figure_spawn_delay = 0
        if (!b.has_figure(BuildingSlot.boat)) {
            self.launch_boat()
        }
    }
}
