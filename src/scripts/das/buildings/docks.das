module docks

require waterside

struct DockBase : Pier {
    function dock_config(var p : building_static_params; image : int) {
        self.waterside_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = image)
            animations.base = Anim(pack = Pack.terrain, id = image)
            animations.wait_n = Anim(pos = int2(132, -7), pack = Pack.spr_ambient, id = 55, offset = 3, max_frames = 25, duration = 8)
            animations.wait_w = Anim(pos = int2(115, 25), pack = Pack.spr_ambient, id = 55, max_frames = 25, duration = 8)
            animations.wait_s = Anim(pos = int2(60, 20), pack = Pack.spr_ambient, id = 55, offset = 1, max_frames = 25, duration = 4)
            animations.wait_e = Anim(pos = int2(49, -4), pack = Pack.spr_ambient, id = 55, offset = 2, max_frames = 25, duration = 4)
            animations.work_n = Anim(pos = int2(152, -13), pack = Pack.spr_ambient, id = 56, offset = 3, max_frames = 20, duration = 8)
            animations.work_w = Anim(pos = int2(123, 16), pack = Pack.spr_ambient, id = 56, max_frames = 20, duration = 8)
            animations.work_s = Anim(pos = int2(65, 14), pack = Pack.spr_ambient, id = 56, offset = 1, max_frames = 20, duration = 4)
            animations.work_e = Anim(pos = int2(38, -12), pack = Pack.spr_ambient, id = 56, offset = 2, max_frames = 20, duration = 4)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            city_sound = "dock"
            labor_category = LaborCategory.industry_commerce
            min_houses_coverage = 50
            meta.text_id = 101
            meta.help_link = "message_building_dock"
            info_sound = "Wavs/DOCK1.WAV"
            building_size = 3
            cost.set(20, 40, 70, 100, 150)
            desirability.value.set(-12)
            desirability.step.set(2)
            desirability.step_size.set(2)
            desirability.radius.set(6)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(1)
            flags.is_industry = true
        }
    }

    function update_animation() {
        b.base_update_animation()
        b.play_animation = b.num_workers > 0
    }

    function update_graphic() {
        b.base_update_graphic()
        let ship = b.trade_ship()
        self.animate_mooring(ship != null && int(ship.action_state) == int(TradeShipAction.moored))
    }
}

[building(type=dock)]
struct Dock : DockBase {
    function config(var p : building_static_params) {
        self.dock_config(p, 49)
    }
}

[building(type=dock_up)]
struct DockUp : DockBase {
    function config(var p : building_static_params) {
        self.dock_config(p, 27)
    }
}
