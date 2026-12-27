module recruiter

require building_base
require building_config

[building(type=recruiter)]
struct Recruiter : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (30, 50, 100, 200, 300)
            laborers = 10
            fire_risk = 4
            damage_risk = 1
            labor_category = LaborCategory.military
            min_houses_coverage = 100
            info_sound = "Wavs/BARRACK.WAV"

            meta { text_id = 136; help_link = "message_building_recruiter_academy" }
            flags { is_military = true }
            desirability { value = -6; step = 1; step_size = 1; radius = 3 }
            planner_update_rule { unique_building = true }

            animations {
                Anim preview { pack = Pack.general; id = 166 }
                Anim base { pack = Pack.general; id = 166 }
                Anim work { pos = (10, 10); pack = Pack.general; id = 166; offset = 1; max_frames = 11 }
            }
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
