module routed

require building_base public
require building_config public

struct RoutedBuilding : BuildingBase {
    function routed_config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 33)
            animations.base = Anim(pack = Pack.terrain, id = 33)
            building_size = 1
            planner_update_rule.is_draggable = true
            flags.no_road_access = true
        }
    }
}
