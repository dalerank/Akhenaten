module wharves

require waterside

struct Config {
    max_warship_wharves : int = 6
}

let settings = Config()

struct Wharf : Pier {
    function wharf_config(var p : building_static_params) {
        self.waterside_config(p)
        with (p) {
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
        with (p) {
            animations.work_w = Anim(pos = int2(80, 7), pack = Pack.spr_ambient, id = 47, max_frames = 24, duration = 3)
            animations.work_s = Anim(pos = int2(65, 7), pack = Pack.spr_ambient, id = 56, offset = 1, max_frames = 20, duration = 4)
            animations.work_e = Anim(pos = int2(55, -27), pack = Pack.spr_ambient, id = 46, offset = 3, max_frames = 24, duration = 4)
            animations.wait_n = Anim(pos = int2(85, 20), pack = Pack.spr_ambient, id = 55, offset = 3, max_frames = 25, duration = 8)
            animations.wait_w = Anim(pos = int2(85, 7), pack = Pack.spr_ambient, id = 55, max_frames = 25, duration = 3)
            animations.wait_s = Anim(pos = int2(65, 22), pack = Pack.spr_ambient, id = 55, offset = 1, max_frames = 25, duration = 4)
            animations.wait_e = Anim(pos = int2(55, -27), pack = Pack.spr_ambient, id = 55, offset = 3, max_frames = 25, duration = 4)
            labor_category = LaborCategory.military
            min_houses_coverage = 50
            fire_risk.set(1)
            damage_risk.set(1)
        }
    }
}

[building(type=fishing_wharf)]
struct FishingWharf : Wharf {
    function config(var p : building_static_params) {
        self.wharf_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 18)
            animations.base = Anim(pack = Pack.terrain, id = 18)
            animations.work_n = Anim(pos = int2(65, 0), pack = Pack.spr_ambient, id = 46, max_frames = 24, duration = 1)
            animations.work_w = Anim(pos = int2(80, 7), pack = Pack.spr_ambient, id = 46, max_frames = 24, duration = 3)
            animations.work_s = Anim(pos = int2(55, -27), pack = Pack.spr_ambient, id = 46, offset = 2, max_frames = 24, duration = 4)
            animations.work_e = Anim(pos = int2(55, -27), pack = Pack.spr_ambient, id = 46, offset = 3, max_frames = 24, duration = 4)
            animations.wait_n = Anim(pos = int2(85, 20), pack = Pack.spr_ambient, id = 55, offset = 3, max_frames = 25, duration = 8)
            animations.wait_w = Anim(pos = int2(85, 7), pack = Pack.spr_ambient, id = 55, max_frames = 25, duration = 3)
            animations.wait_s = Anim(pos = int2(50, 17), pack = Pack.spr_ambient, id = 55, offset = 2, max_frames = 25, duration = 4)
            animations.wait_e = Anim(pos = int2(55, -27), pack = Pack.spr_ambient, id = 55, offset = 3, max_frames = 25, duration = 4)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            output.resource = Resource.fish
            labor_category = LaborCategory.food_production
            min_houses_coverage = 100
            meta.text_id = 102
            meta.help_link = "message_building_fishing_wharf"
            building_size = 2
            cost.set(40, 70, 100, 150, 300)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(6)
            fire_risk.set(4)
            damage_risk.set(1)
            flags.is_food = true
        }
        with (p.fishing_wharf()) {
            max_storage = uint16(400)
            wait_time_multiplier = uint8(5)
            wait_time_base = uint8(102)
        }
    }

    function on_place_checks() {
        b.base_on_place_checks()
        self.check_shipwright()
    }

    function update_graphic() {
        b.base_update_graphic()
        let boat = b.slot_figure(BuildingSlot.boat)
        if (boat == null) {
            b.set_animation("none")
            return
        }
        let at_wharf = int(boat.action_state) == int(FishingBoatAction.at_wharf)
        if (at_wharf && b.slot_figure(BuildingSlot.cartpusher) != null) {
            b.set_animation("none")
            return
        }
        self.animate_mooring(at_wharf)
    }
}

[building(type=transport_wharf)]
struct TransportWharf : MilitaryWharf {
    function config(var p : building_static_params) {
        self.military_wharf_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 17)
            animations.base = Anim(pack = Pack.terrain, id = 17)
            animations.work_n = Anim(pos = int2(65, 0), pack = Pack.spr_ambient, id = 47, max_frames = 24, duration = 1)
            meta.text_id = 174
            meta.help_link = "message_building_transport_wharf"
            building_size = 2
            cost.set(40, 70, 100, 150, 300)
            desirability.value.set(-8)
            desirability.step.set(2)
            desirability.step_size.set(2)
            desirability.radius.set(4)
            laborers.set(5)
        }
    }

    function update_graphic() {
        b.base_update_graphic()
        let ship = b.slot_figure(BuildingSlot.boat)
        self.animate_mooring(ship != null && (int(ship.action_state) == int(TransportShipAction.waiting) || int(ship.action_state) == int(TransportShipAction.docked)))
    }
}

[building(type=warship_wharf)]
struct WarshipWharf : MilitaryWharf {
    function config(var p : building_static_params) {
        self.military_wharf_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 28)
            animations.base = Anim(pack = Pack.terrain, id = 28)
            meta.text_id = 175
            meta.help_link = "message_building_warship_wharf"
            building_size = 3
            cost.set(120, 150, 200, 300, 400)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(15)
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

    function update_graphic() {
        b.base_update_graphic()
        let ship = b.slot_figure(BuildingSlot.boat)
        self.animate_mooring(ship != null && (int(ship.action_state) == int(WarshipAction.waiting) || int(ship.action_state) == int(WarshipAction.docked)))
    }
}
