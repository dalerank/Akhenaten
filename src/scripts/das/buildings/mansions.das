module mansions

require building_base
require building_config

struct Mansion : BuildingBase {
    function mansion_config(var p : building_static_params) {
        p {
            city_sound = "mansion"
            labor_category = LaborCategory.none

            flags { is_administration = true }
            needs { groundwater = true }
            planner_update_rule { unique_building = true }
        }
    }
}

[building(type=personal_mansion)]
struct PersonalMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        p {
            building_size = 3
            cost = (30, 50, 100, 200, 400)
            laborers = 0
            fire_risk = 4
            damage_risk = 1
            info_sound = "Wavs/GOV_MAN1.WAV"

            meta { text_id = 103; help_link = "message_building_mansion" }
            desirability { value = 12; step = 2; step_size = -2; radius = 4 }

            animations {
                Anim preview { pack = Pack.general; id = 85 }
                Anim base { pack = Pack.general; id = 85 }
                Anim work { pos = (30, -70); pack = Pack.general; id = 85; offset = 1; max_frames = 12; duration = 3 }
            }
        }
    }
}

[building(type=family_mansion)]
struct FamilyMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        p {
            building_size = 4
            cost = (80, 120, 150, 200, 300)
            laborers = 0
            fire_risk = 4
            damage_risk = 1
            info_sound = "Wavs/GOV_MAN2.WAV"

            meta { text_id = 103; help_link = "message_building_mansion" }
            desirability { value = 20; step = 2; step_size = -3; radius = 5 }

            animations {
                Anim preview { pack = Pack.general; id = 86 }
                Anim base { pack = Pack.general; id = 86 }
                Anim work { pos = (46, -63); pack = Pack.general; id = 86; offset = 1; max_frames = 12; duration = 3 }
            }
        }
    }
}

[building(type=dynasty_mansion)]
struct DynastyMansion : Mansion {
    function config(var p : building_static_params) {
        self.mansion_config(p)
        p {
            building_size = 5
            cost = (140, 200, 300, 400, 500)
            laborers = 0
            fire_risk = 4
            damage_risk = 1
            info_sound = "Wavs/GOV_MAN3.WAV"

            desirability { value = 28; step = 2; step_size = -4; radius = 6 }

            animations {
                Anim preview { pack = Pack.general; id = 87 }
                Anim base { pack = Pack.general; id = 87 }
                Anim work { pos = (49, -64); pack = Pack.general; id = 87; offset = 1; max_frames = 12; duration = 3 }
            }
        }
    }
}
