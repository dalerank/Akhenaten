module wharves

require waterside

struct Config {
    max_warship_wharves : int = 6
    docking_offset : int = 2
}

let settings = Config()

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

    function ship() : FigureType {
        return FigureType.none
    }

    function request_ship() {
    }

    function drop_lost_ship() {
        let boat = b.slot_figure(BuildingSlot.boat)
        if (boat == null || boat.figure_type != self.ship()) {
            b.clear_slot(BuildingSlot.boat)
        }
    }

    function on_undo() {
        b.clear_slot(BuildingSlot.boat)
    }

    function spawn_figure() {
        b.check_labor_problem()
        self.drop_lost_ship()
        if (b.has_road_access) {
            b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        }
    }

    function update_day() {
        b.base_update_day()
        self.drop_lost_ship()
    }

    function update_month() {
        b.base_update_month()
        b.update_docking_points(settings.docking_offset)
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

            fishing_wharf {
                max_storage = 400
                wait_time_multiplier = 5
                wait_time_base = 102
            }
        }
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
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }

            animations {
                Anim preview { pack = Pack.terrain; id = 28 }
                Anim base { pack = Pack.terrain; id = 28 }
            }
        }
    }

    function refuse(var p : PlannerPreview; reason : string) {
        p.set_warning(reason)
        p.state = CAN_NOT_PLACE
    }

    function can_place(var p : PlannerPreview) {
        if (p.state != CAN_PLACE) {
            return
        }
        if (count_buildings(BuildingType.warship_wharf) >= settings.max_warship_wharves) {
            self.refuse(p, "#full_complement_of_warship_wharves")
        } elif (!p.tile.is_connected_to_open_water()) {
            self.refuse(p, "#inland_lake_has_no_sea_access")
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
