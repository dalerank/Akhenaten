module military_academy

require building_base
require building_config

struct MilitaryAcademyBase : BuildingBase {
    function config_common(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 173)
            animations.base = Anim(pack = Pack.general, id = 173)
            animations.work = Anim(pos = int2(33, -38), pack = Pack.general, id = 173, offset = 1, max_frames = 12)
            labor_category = LaborCategory.military
            meta.text_id = 135
            meta.help_link = "message_building_recruiter_academy"
            info_sound = "Wavs/BARRACK.WAV"
            building_size = 4
            planner_update_rule.unique_building = true
            min_houses_coverage = 100
            desirability.value.set(8)
            desirability.step.set(2)
            desirability.step_size.set(-2)
            desirability.radius.set(6)
            fire_risk.set(4)
            damage_risk.set(1)
            flags.is_military = true
            flags.work_anim = true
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
        p.cost.set(240, 300, 500, 1000, 1500)
        p.laborers.set(25)
    }
}

[building(types=(military_academy_2, military_academy_3))]
struct MilitaryAcademyUpgraded : MilitaryAcademyBase {
    function config(var p : building_static_params) {
        self.config_common(p)
        p.cost.set(300, 500, 1000, 1500, 2000)
        p.laborers.set(30)
    }
}
