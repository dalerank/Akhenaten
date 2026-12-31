module wharves

require waterside
require building_data

struct Config {
    max_warship_wharves : int = 6
    docking_offset : int = 2
    fishing_docking_offset : int = 1
    fish_load : int = 100
    max_boat_spawn_delay : int = 255
    max_first_wait : int = 30
    docker_images_per_frame : int = 4
}

struct WharfData {
    fish_caught : uint8
    no_fishing_points_warning : uint8
    boat_spawn_delay : uint8
    docker_frame : uint8
}

let settings = Config()

function mooring_tile(wharf : Building) : Tile {
    return wharf.tile.water_beside(int(wharf.size))
}

struct Wharf : Pier {
    function wharf_config(var p : building_static_params) {
        self.waterside_config(p)
        p {
            city_sound = "wharf"
            info_sound = "Wavs/shipyrd_r.wav"
        }
    }

    function check_shipwright() {
        if (count_active_buildings(BuildingType.shipwright) == 0) {
            show_construction_warning("#warning_shipwright_needed")
        }
    }

    function ship() : FigureType {
        return FigureType.none
    }

    function docking_offset() : int {
        return settings.docking_offset
    }

    function drop_lost_ship() {
        let boat = b.slot_figure(BuildingSlot.boat)
        if (boat == null || boat.figure_type != self.ship()) {
            b.clear_slot(BuildingSlot.boat)
        }
    }

    function place_on_map(orientation : int) {
        b.place_water_tiles(b.params().first_image("base") + view_orientation(orientation))
    }

    function on_create(orientation : int) {
        b.orientation = orientation
    }

    function on_place_update_tiles(orientation, style : int) {
        self.place_on_map(orientation)
    }

    function update_map_orientation(orientation : int) {
        self.place_on_map(b.orientation)
    }

    function on_undo() {
        b.clear_slot(BuildingSlot.boat)
    }

    function draw_ornaments() {
    }

    function update_day() {
        b.base_update_day()
        self.drop_lost_ship()
    }

    function update_month() {
        b.base_update_month()
        b.update_docking_points(self.docking_offset())
    }
}

struct MilitaryWharf : Wharf {
    function military_wharf_config(var p : building_static_params) {
        self.wharf_config(p)
        p {
            fire_risk = 1
            damage_risk = 1
            labor_category = LaborCategory.military
            min_houses_coverage = 50
        }
    }

    function request_ship() {
    }

    function spawn_figure() {
        b.check_labor_problem()
        self.drop_lost_ship()
        if (b.has_road_access) {
            b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        }
    }

    function update_count() {
        b.base_update_count()
        if (b.num_workers > 0 && b.has_open_water_access && b.slot_figure(BuildingSlot.boat) == null) {
            self.request_ship()
        }
    }
}

[building(type=fishing_wharf)]
struct FishingWharf : Wharf {
    d : WharfData?

    function saved_bytes() : int {
        return typeinfo offsetof<docker_frame>(type<WharfData>)
    }

    function config(var p : building_static_params) {
        self.wharf_config(p)
        p {
            building_size = 2
            cost = (40, 70, 100, 150, 300)
            laborers = 6
            fire_risk = 4
            damage_risk = 1
            labor_category = LaborCategory.food_production
            min_houses_coverage = 100

            meta { text_id = 102; help_link = "message_building_fishing_wharf" }
            flags { is_food = true }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }
            output { resource = Resource.fish }

            animations {
                Anim preview { pack = Pack.terrain; id = 18 }
                Anim base { pack = Pack.terrain; id = 18 }
                Anim work_n {
                    pos = (75, 10)
                    pack = Pack.spr_ambient
                    id = 46
                    offset = 3
                    max_frames = 24
                    duration = 4
                }
                Anim work_w { pos = (78, 7); pack = Pack.spr_ambient; id = 46; max_frames = 24; duration = 4 }
                Anim work_s {
                    pos = (62, 18)
                    pack = Pack.spr_ambient
                    id = 46
                    offset = 1
                    max_frames = 24
                    duration = 4
                }
                Anim work_e {
                    pos = (48, 8)
                    pack = Pack.spr_ambient
                    id = 46
                    offset = 2
                    max_frames = 24
                    duration = 4
                }
                Anim wait_n {
                    pos = (75, 10)
                    pack = Pack.spr_ambient
                    id = 55
                    offset = 3
                    max_frames = 24
                    duration = 4
                }
                Anim wait_w { pos = (78, 7); pack = Pack.spr_ambient; id = 55; max_frames = 24; duration = 4 }
                Anim wait_s {
                    pos = (62, 18)
                    pack = Pack.spr_ambient
                    id = 55
                    offset = 1
                    max_frames = 24
                    duration = 4
                }
                Anim wait_e {
                    pos = (48, 8)
                    pack = Pack.spr_ambient
                    id = 55
                    offset = 2
                    max_frames = 24
                    duration = 4
                }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }
        }
    }

    function on_tick(refresh_only : int) {
        if (b.anim.valid) {
            d.docker_frame = uint8((int(d.docker_frame) + 1) % (int(b.anim.max_frames) * int(b.anim.frame_duration)))
        }
    }

    function draw_ornaments() {
        if (b.anim.valid) {
            let frame = int(d.docker_frame) / int(b.anim.frame_duration)
            b.draw_ornament_sprite(b.anim.start_frame + frame * settings.docker_images_per_frame,
                int2(b.anim.pos.x, b.anim.pos.y))
        }
    }

    function highlight_access_tiles() {
        b.mooring_tile().highlight(HighlightMode.green)
    }

    function on_place_checks() {
        b.base_on_place_checks()
        self.check_shipwright()
    }

    function update_graphic() {
        b.base_update_graphic()
        let boat = b.slot_figure(BuildingSlot.boat)
        self.animate_mooring(boat != null && int(boat.action_state) == int(FishingBoatAction.at_wharf))
    }

    function ship() : FigureType {
        return FigureType.fishing_boat
    }

    function docking_offset() : int {
        return settings.fishing_docking_offset
    }

    function update_count() {
        if (b.num_workers > 0 && b.has_open_water_access && !game_feature.gameplay_fishing_wharf_spawn_boats
                && b.slot_figure(BuildingSlot.boat) == null) {
            request_fishing_boat()
        }
        count_industry(Resource.fish, b.num_workers > 0)
    }

    function launch_boat() {
        let dock = b.mooring_tile()
        if (!dock.valid || !dock.has_terrain(TERRAIN_WATER)) {
            return
        }
        var boat = figure_create(FigureType.fishing_boat, dock, DIR_BOTTOM_LEFT)
        boat.action_state = int16(int(FishingBoatAction.created))
        boat.home_building_id = b.id
        b.fill_slot(BuildingSlot.boat, *boat)
        random_next()
        boat.wait_ticks = int16(random_short() % settings.max_first_wait)
    }

    function spawn_boat() {
        let delay = b.figure_spawn_timer()
        if (delay == -1 || b.slot_figure(BuildingSlot.boat) != null) {
            return
        }
        d.boat_spawn_delay = uint8(min(int(d.boat_spawn_delay) + 1, settings.max_boat_spawn_delay))
        if (int(d.boat_spawn_delay) > delay) {
            d.boat_spawn_delay = uint8(0)
            self.launch_boat()
        }
    }

    function send_catch() {
        if (b.get_figure(BuildingSlot.cartpusher).figure_type == FigureType.cart_pusher || b.figure_spawn_delay == 0) {
            return
        }
        b.figure_spawn_delay = 0
        d.fish_caught = uint8(0)
        let blessed = temple_complex_has_oracle(BuildingType.temple_complex_osiris)
        let cart = b.create_cartpusher(Resource.fish, blessed ? settings.fish_load * 2 : settings.fish_load,
            int(CartpusherAction.initial), BuildingSlot.cartpusher)
        if (cart != null) {
            b.produced_resources(Resource.fish, cart.resource_amount)
        }
    }

    function spawn_figure() {
        b.check_labor_problem()
        self.drop_lost_ship()
        if (!b.has_road_access) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        if (game_feature.gameplay_fishing_wharf_spawn_boats) {
            self.spawn_boat()
        }
        if (game_feature.gameplay_change_fishing_boat_remake) {
            b.spawn_goods_cartpusher()
        } else {
            self.send_catch()
        }
    }
}

[building(type=transport_wharf)]
struct TransportWharf : MilitaryWharf {
    function ship() : FigureType {
        return FigureType.transport_ship
    }

    function request_ship() {
        request_transport_ship()
    }

    function config(var p : building_static_params) {
        self.military_wharf_config(p)
        p {
            building_size = 2
            cost = (40, 70, 100, 150, 300)
            laborers = 5

            meta { text_id = 174; help_link = "message_building_transport_wharf" }
            desirability { value = -8; step = 2; step_size = 2; radius = 4 }

            animations {
                Anim preview { pack = Pack.terrain; id = 17 }
                Anim base { pack = Pack.terrain; id = 17 }
            }
        }
    }
}

[building(type=warship_wharf)]
struct WarshipWharf : MilitaryWharf {
    function ship() : FigureType {
        return FigureType.warship
    }

    function request_ship() {
        request_warship_ship()
    }

    function config(var p : building_static_params) {
        self.military_wharf_config(p)
        p {
            building_size = 3
            cost = (120, 150, 200, 300, 400)
            laborers = 15

            meta { text_id = 175; help_link = "message_building_warship_wharf" }
            needs { river_access = true }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }

            animations {
                Anim preview { pack = Pack.terrain; id = 28 }
                Anim base { pack = Pack.terrain; id = 28 }
            }
        }
    }

    function can_place(var p : PlannerPreview) {
        if (p.state == CAN_PLACE && count_buildings(BuildingType.warship_wharf) >= settings.max_warship_wharves) {
            p.set_warning("#full_complement_of_warship_wharves")
            p.state = CAN_NOT_PLACE
        }
    }

    function finalize_check(var p : PlannerPreview) {
        self.can_place(p)
    }

    function on_place_checks() {
        b.base_on_place_checks()
        self.check_shipwright()
    }
}
