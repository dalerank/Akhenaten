module shrine

require building_base public
require building_config public

struct Shrine : BuildingBase {
    function shrine_config(var p : building_static_params) {
        with (p) {
            always_work = true
            road_access_distance = 2
            labor_category = LaborCategory.religion
            meta.text_id = 161
            meta.help_link = "message_building_shrine_and_temple"
            building_size = 1
            cost.set(20, 30, 50, 80, 120)
            desirability.value.set(4)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(4)
            laborers.set(0)
            fire_risk.set(0)
            damage_risk.set(2)
            flags.is_shrine = true
            flags.is_religion = true
            flags.no_road_access = true
        }
    }
}
