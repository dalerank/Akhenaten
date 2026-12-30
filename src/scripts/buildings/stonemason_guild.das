module stonemason_guild

require building_base
require building_config

[building(type=stonemasons_guild)]
struct StonemasonGuild : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (30, 50, 80, 100, 150)
            laborers = 12
            fire_risk = 0
            damage_risk = 1
            labor_category = LaborCategory.infrastructure
            info_advisors = [Advisor.labor]
            max_walkers = 1

            meta { text_id = 173; help_link = "message_construction_guilds" }
            flags { is_guild = true; is_industry = true; work_anim = true }
            desirability { value = -6; step = 1; step_size = 1; radius = 4 }

            animations {
                Anim preview { pack = Pack.general; id = 88 }
                Anim base { pack = Pack.general; id = 88 }
                Anim work { pos = (73, -12); pack = Pack.general; id = 88; offset = 1; max_frames = 12; duration = 4 }
            }

            stonemason_guild {
                staff_tiers.add(percent = 100, figures = 4)
                staff_tiers.add(percent = 75, figures = 3)
                staff_tiers.add(percent = 50, figures = 2)
                staff_tiers.add(percent = 25, figures = 1)
            }
        }
    }
}
