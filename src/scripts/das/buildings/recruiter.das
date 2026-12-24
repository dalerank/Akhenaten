module recruiter

require building_base
require building_config

[building(type=recruiter)]
struct Recruiter : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 166)
            animations.base = Anim(pack = Pack.general, id = 166)
            animations.work = Anim(pos = int2(10, 10), pack = Pack.general, id = 166, offset = 1, max_frames = 11)
            labor_category = LaborCategory.military
            min_houses_coverage = 100
            meta.text_id = 136
            meta.help_link = "message_building_recruiter_academy"
            info_sound = "Wavs/BARRACK.WAV"
            building_size = 3
            planner_update_rule.unique_building = true
            cost.set(30, 50, 100, 200, 300)
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(10)
            fire_risk.set(4)
            damage_risk.set(1)
            flags.is_military = true
        }
    }

    function add_resource(resource : int; amount : int) {
        if (resource == int(Resource.weapons)) {
            b.store_resource(Resource.weapons, amount)
        } elif (resource == int(Resource.chariots)) {
            b.store_resource(Resource.chariots, amount)
        }
    }
}
