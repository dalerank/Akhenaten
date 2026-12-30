module roadblock

require building_base
require building_config

[building(type=roadblock)]
struct Roadblock : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (1, 2, 5, 10, 20)
            fire_proof = true
            damage_proof = true
            labor_category = LaborCategory.government

            meta { text_id = 155; help_link = "message_building_roadblock" }
            flags { no_road_access = true }

            animations {
                Anim preview { pack = Pack.general; id = 98 }
                Anim base { pack = Pack.general; id = 98 }
                Anim minimap { pack = Pack.general; id = 149; offset = 5 }
            }
        }
    }
}
