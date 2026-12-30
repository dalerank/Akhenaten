module shrine

require building_base public
require building_config public

struct Shrine : BuildingBase {
    function shrine_config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (20, 30, 50, 80, 120)
            laborers = 0
            fire_risk = 0
            damage_risk = 2
            always_work = true
            road_access_distance = 2
            labor_category = LaborCategory.religion

            meta { text_id = 161; help_link = "message_building_shrine_and_temple" }
            flags { is_shrine = true; is_religion = true; no_road_access = true }
            desirability { value = 4; step = 1; step_size = -1; radius = 4 }
        }
    }
}
