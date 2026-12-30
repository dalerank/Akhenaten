module ferry

require ferry_routes
require service
require waterside

struct Config {
    docking_offset : int = 2
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, -1)
}

let settings = Config()

let CORNER = fixed_array(int2(0, 0), int2(-1, 0), int2(-1, -1), int2(0, -1))

function site_corner(p : PlannerPreview) : Tile {
    return p.tile + CORNER[view_orientation() / 2] * (LANDING_SIZE - 1)
}

function pick_landing(var p : PlannerPreview; var hovered : Building) : bool {
    if (hovered.linked_ferry != FERRY_LINK_NONE) {
        return false
    }
    if (p.ferry_placement == FerryPlacement.none) {
        p.ferry_placement = FerryPlacement.first_existing
        p.first_landing = hovered
        return true
    }
    var first = p.first_landing
    if (p.ferry_placement != FerryPlacement.first_placed || first == null || first.id == hovered.id
        || !route_to_first(hovered.tile, hovered.orientation, *first)) {
        return false
    }
    link_landings(hovered, *first)
    p.ferry_placement = FerryPlacement.none
    update_ferry_routes()
    return true
}

function has_opposite_bank(p : PlannerPreview; site : Tile; facing : int) : bool {
    if (p.ferry_placement == FerryPlacement.none) {
        return has_far_bank(site, facing)
    }
    let first = p.first_landing
    return first != null && route_to_first(site, facing, *first)
}

[building(type=ferry)]
struct Ferry : Waterside {
    function config(var p : building_static_params) {
        self.waterside_config(p)
        p {
            building_size = LANDING_SIZE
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

    function lay_tiles(orientation : int) {
        let image = b.params().first_image("base") + orientation
        b.place_water_tiles(image)
        b.place_tiles(image, TERRAIN_BUILDING | TERRAIN_ROAD | TERRAIN_FERRY_ROUTE)
    }

    function on_place_update_tiles(orientation, style : int) {
        self.lay_tiles(orientation)
    }

    function update_map_orientation(orientation : int) {
        self.lay_tiles(view_orientation(b.orientation))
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

    function can_place(var p : PlannerPreview) {
        if (follows_remake()) {
            return
        }
        let site = p.site_corner()
        var hovered = landing_at(site)
        if (hovered != null) {
            if (p.pick_landing(*hovered)) {
                p.set_warning("")
                p.state = CAN_NOT_PLACE
            }
            return
        }
        let facing = site.shore_facing(LANDING_SIZE)
        if (facing >= 0 && !p.has_opposite_bank(site, facing)) {
            p.set_warning("#no_valid_spot_for_ferry_landing")
            p.state = CAN_NOT_PLACE
        }
    }

    function construction_place(var p : PlannerPreview) {
        var landing = p.place_building()
        p.items = landing != null ? 1 : 0
        if (landing == null || follows_remake()) {
            return
        }
        if (p.ferry_placement == FerryPlacement.none) {
            landing.linked_ferry = FERRY_LINK_PENDING
            p.first_landing = *landing
            p.ferry_placement = FerryPlacement.first_placed
            send_city_warning("#place_other_ferry_landing")
            return
        }
        var first = p.first_landing
        if (first != null) {
            link_landings(*landing, *first)
            if (p.ferry_placement == FerryPlacement.first_placed) {
                first.remember_for_undo()
            }
        }
        p.ferry_placement = FerryPlacement.none
    }

    function finalize_cost(var p : PlannerPreview) {
        if (!follows_remake() && p.ferry_placement == FerryPlacement.none) {
            p.cost = 0
        }
    }
}
