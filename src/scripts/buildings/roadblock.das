module roadblock

require building_base
require building_config

function pass_bit(permission : int) : uint {
    return 1u << uint(permission)
}

function lets_through(roadblock : Building; permission : int) : bool {
    return (roadblock.exceptions & pass_bit(permission)) != 0u
}

function toggle_pass(var roadblock : Building; permission : int) {
    if (roadblock.building_type == BuildingType.roadblock) {
        roadblock.exceptions ^= pass_bit(permission)
    }
}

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
            flags { no_road_access = true; walk_through = true }

            animations {
                Anim preview { pack = Pack.general; id = 98 }
                Anim base { pack = Pack.general; id = 98 }
                Anim minimap { pack = Pack.general; id = 149; offset = 5 }
            }
        }
    }
}
