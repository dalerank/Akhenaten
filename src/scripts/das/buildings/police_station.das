module police_station

require service
require building_config

[building(type=police_station)]
struct PoliceStation : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 64)
            animations.base = Anim(pack = Pack.general, id = 64)
            animations.work = Anim(pos = int2(20, -40), pack = Pack.general, id = 64, offset = 1, max_frames = 12)
            overlay_anims.weapons = OverlayAnim(pos = int2(20, -20), pack = Pack.general, id = 99, offset = 12, resource = Resource.weapons, stack = true, max_count = 1, default_active = true)
            labor_category = LaborCategory.infrastructure
            city_sound = "police"
            min_houses_coverage = 100
            meta.text_id = 88
            meta.help_link = "message_building_police_station"
            building_size = 1
            cost.set(6, 24, 30, 36, 45)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(6)
            fire_risk.set(2, 8, 10, 12, 15)
            damage_risk.set(0)
            flags.is_infrastructure = true
        }
    }
}
