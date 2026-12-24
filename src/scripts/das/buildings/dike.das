module dike

require building_base
require building_config

[building(type=dike)]
struct Dike : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 138, offset = 27)
            animations.base = Anim(pack = Pack.general, id = 138)
            building_size = 1
            planner_update_rule.is_draggable = true
            build_menu_text = "#building_dike"
            info_title_id = "#building_dike"
            fire_proof = true
            damage_proof = true
            cost.set(3, 6, 10, 15, 25)
            laborers.set(0)
            fire_risk.set(0)
            damage_risk.set(0)
            flags.is_infrastructure = true
            flags.no_road_access = true
        }
    }
}
