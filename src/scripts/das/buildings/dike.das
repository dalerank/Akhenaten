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

    function can_construction_start(var p : PlannerPreview) {
        let start = p.drag_start
        p.allow = game_feature("gameplay_enhanced_flood_basins") && start.can_place_dike() && find_build_route(RoutedMode.dike, start)
    }

    function place(var p : PlannerPreview) : bool {
        if (!game_feature("gameplay_enhanced_flood_basins")) {
            return false
        }
        restore_map_before_build(false)
        let start = p.drag_start
        if (!start.can_place_dike() || !p.tile.can_place_dike() || !find_build_route(RoutedMode.dike, start)) {
            return false
        }
        return place_routed(RoutedMode.dike, start, p.tile, p.items)
    }

    function construction_update(var p : PlannerPreview) {
        self.place(p)
    }

    function construction_place(var p : PlannerPreview) {
        if (self.place(p)) {
            update_land_routing()
            rebuild_flood_basins()
        }
    }
}
