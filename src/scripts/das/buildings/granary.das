module granary

require building_base
require building_config

[building(type=granary)]
struct Granary : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 99)
            animations.base = Anim(pack = Pack.general, id = 99)
            animations.work = Anim(pack = Pack.spr_ambient, id = 47, max_frames = 23)
            animations.resources = Anim(pack = Pack.general, id = 99, offset = 3)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            city_sound = "granary"
            overlay = Overlay.food_stocks
            labor_category = LaborCategory.infrastructure
            min_houses_coverage = 100
            meta.text_id = 98
            meta.help_link = "message_building_granary"
            info_sound = "Wavs/GRANARY1.wav"
            building_size = 4
            planner_update_rule.roads = true
            cost.set(50, 70, 100, 200, 300)
            desirability.value.set(-8)
            desirability.step.set(1)
            desirability.step_size.set(-2)
            desirability.radius.set(4)
            laborers.set(20)
            fire_risk.set(0)
            damage_risk.set(5)
            flags.is_food = true
            flags.keeps_visitor_paths = true
            flags.perimeter_access = true
        }
        self.stock_config(p)
    }

    function stock_config(var p : building_static_params) {
        with (p.granary()) {
            begin_spot_pos = int2(110, -74)
            res_image_offsets.push(int2(0, 0))
            res_image_offsets.push(int2(16, 9))
            res_image_offsets.push(int2(35, 18))
            res_image_offsets.push(int2(51, 26))
            res_image_offsets.push(int2(-16, 7))
            res_image_offsets.push(int2(1, 16))
            res_image_offsets.push(int2(20, 26))
            res_image_offsets.push(int2(37, 35))
            min_workers_percent_for_tasks = uint8(50)
            min_workers_percent_for_accepting = uint8(75)
            min_workers_percent_for_getting = uint8(100)
            max_capacty_stored = uint16(3200)
            allow_food_types = uint8(4)
        }
    }
}
