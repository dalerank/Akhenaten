module dike

require building_base
require building_config

[building(type=dike)]
struct Dike : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (3, 6, 10, 15, 25)
            laborers = 0
            fire_risk = 0
            damage_risk = 0
            build_menu_text = "#building_dike"
            info_title_id = "#building_dike"
            fire_proof = true
            damage_proof = true

            flags { is_infrastructure = true; no_road_access = true }
            planner_update_rule { is_draggable = true }

            animations {
                Anim preview { pack = Pack.general; id = 138; offset = 27 }
                Anim base { pack = Pack.general; id = 138 }
            }
        }
    }
}
