module clear_land

require building_base

[building(type=clear_land)]
struct ClearLand : BuildingBase {
    function config(var p : building_static_params) {
        p.building_size = 1
        p.planner_update_rule.is_draggable = true
        p.hide_in_debug = true
    }
}
