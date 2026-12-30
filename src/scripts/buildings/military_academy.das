module military_academy

require building_base
require building_config

struct MilitaryAcademyBase : BuildingBase {
    function config_common(var p : building_static_params) {
        p {
            building_size = 4
            fire_risk = 4
            damage_risk = 1
            labor_category = LaborCategory.military
            info_sound = "Wavs/BARRACK.WAV"
            min_houses_coverage = 100

            meta { text_id = 135; help_link = "message_building_recruiter_academy" }
            flags { is_military = true; work_anim = true }
            desirability { value = 8; step = 2; step_size = -2; radius = 6 }
            planner_update_rule { unique_building = true }

            animations {
                Anim preview { pack = Pack.general; id = 173 }
                Anim base { pack = Pack.general; id = 173 }
                Anim work { pos = (33, -38); pack = Pack.general; id = 173; offset = 1; max_frames = 12 }
            }
        }
    }

    function spawn_figure() {
        if (b.has_road_access) {
            b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        }
    }
}

[building(type=military_academy)]
struct MilitaryAcademy : MilitaryAcademyBase {
    function config(var p : building_static_params) {
        self.config_common(p)
        p {
            cost = (240, 300, 500, 1000, 1500)
            laborers = 25
        }
    }
}

[building(types=(military_academy_2, military_academy_3))]
struct MilitaryAcademyUpgraded : MilitaryAcademyBase {
    function config(var p : building_static_params) {
        self.config_common(p)
        p {
            cost = (300, 500, 1000, 1500, 2000)
            laborers = 30
        }
    }
}
