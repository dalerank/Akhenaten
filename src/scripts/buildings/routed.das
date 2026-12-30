module routed

require building_base public
require building_config public

struct RoutedBuilding : BuildingBase {
    function routed_config(var p : building_static_params) {
        p {
            building_size = 1

            flags { no_road_access = true }
            planner_update_rule { is_draggable = true }

            animations {
                Anim preview { pack = Pack.terrain; id = 33 }
                Anim base { pack = Pack.terrain; id = 33 }
            }
        }
    }
}
