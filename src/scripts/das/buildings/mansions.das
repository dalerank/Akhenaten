module mansions

require building_base
require building_config

struct Mansion : BuildingBase {
    function mansion_config(var p : building_static_params) {
        with (p) {
            city_sound = "mansion"
            labor_category = LaborCategory.none
            planner_update_rule.unique_building = true
            needs.groundwater = true
            flags.is_administration = true
        }
    }
}

[building(type=personal_mansion)]
struct PersonalMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 85)
            animations.base = Anim(pack = Pack.general, id = 85)
            animations.work = Anim(pos = int2(30, -70), pack = Pack.general, id = 85, offset = 1, max_frames = 12, duration = 3)
            meta.text_id = 103
            meta.help_link = "message_building_mansion"
            info_sound = "Wavs/GOV_MAN1.WAV"
            building_size = 3
            cost.set(30, 50, 100, 200, 400)
            desirability.value.set(12)
            desirability.step.set(2)
            desirability.step_size.set(-2)
            desirability.radius.set(4)
            laborers.set(0)
            fire_risk.set(4)
            damage_risk.set(1)
        }
    }
}

[building(type=family_mansion)]
struct FamilyMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 86)
            animations.base = Anim(pack = Pack.general, id = 86)
            animations.work = Anim(pos = int2(46, -63), pack = Pack.general, id = 86, offset = 1, max_frames = 12, duration = 3)
            meta.text_id = 103
            meta.help_link = "message_building_mansion"
            info_sound = "Wavs/GOV_MAN2.WAV"
            building_size = 4
            cost.set(80, 120, 150, 200, 300)
            desirability.value.set(20)
            desirability.step.set(2)
            desirability.step_size.set(-3)
            desirability.radius.set(5)
            laborers.set(0)
            fire_risk.set(4)
            damage_risk.set(1)
        }
    }
}

[building(type=dynasty_mansion)]
struct DynastyMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 87)
            animations.base = Anim(pack = Pack.general, id = 87)
            animations.work = Anim(pos = int2(49, -64), pack = Pack.general, id = 87, offset = 1, max_frames = 12, duration = 3)
            info_sound = "Wavs/GOV_MAN3.WAV"
            building_size = 5
            cost.set(140, 200, 300, 400, 500)
            desirability.value.set(28)
            desirability.step.set(2)
            desirability.step_size.set(-4)
            desirability.radius.set(6)
            laborers.set(0)
            fire_risk.set(4)
            damage_risk.set(1)
        }
    }
}
