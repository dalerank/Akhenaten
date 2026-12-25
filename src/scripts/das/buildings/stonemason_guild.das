module stonemason_guild

require building_base
require building_config

[building(type=stonemasons_guild)]
struct StonemasonGuild : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 88)
            animations.base = Anim(pack = Pack.general, id = 88)
            animations.work = Anim(pos = int2(73, -12), pack = Pack.general, id = 88, offset = 1, max_frames = 12, duration = 4)
            labor_category = LaborCategory.infrastructure
            building_size = 2
            meta.text_id = 173
            meta.help_link = "message_construction_guilds"
            info_advisors.set(int(Advisor.labor))
            cost.set(30, 50, 80, 100, 150)
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(0)
            damage_risk.set(1)
            max_walkers = uint8(1)
            flags.is_guild = true
            flags.is_industry = true
            flags.work_anim = true
        }
        p.stonemason_staff_tier(100, 4)
        p.stonemason_staff_tier(75, 3)
        p.stonemason_staff_tier(50, 2)
        p.stonemason_staff_tier(25, 1)
    }
}
