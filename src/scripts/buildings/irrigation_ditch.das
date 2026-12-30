module irrigation_ditch

require routed

[building(type=irrigation_ditch)]
struct IrrigationDitch : RoutedBuilding {
    function config(var p : building_static_params) {
        self.routed_config(p)
        p {
            cost = (2, 4, 7, 10, 15)

            animations {
                Anim set_begin { pack = Pack.terrain; id = 9 }
            }

            irrigation_ditch {
                canal_irrigation_value_multiplier = 2
            }
        }
    }

    function can_construction_start(var p : PlannerPreview) {
        let start = p.drag_start
        let free = start.has_terrain(TERRAIN_ROAD | TERRAIN_CANAL | TERRAIN_FLOODPLAIN) || !start.has_terrain(TERRAIN_NOT_CLEAR | TERRAIN_WATER)
        p.allow = find_build_route(RoutedMode.canals, start) && free
    }

    function ghost_allow_tile(var p : PlannerPreview) {
        p.allow = p.allow || !p.in_progress
    }

    function construction_update(var p : PlannerPreview) {
        restore_map_before_build(false)
        let start = p.drag_start
        let end = p.tile
        if (!find_build_route(RoutedMode.canals, start)) {
            return
        }
        p.items = place_routed(RoutedMode.canals, start, end)
        if (p.items > 0) {
            update_canal_images(Tile(min(start.x, end.x) - 2, min(start.y, end.y) - 2), Tile(max(start.x, end.x) + 2, max(start.y, end.y) + 2))
        }
    }

    function construction_place(var p : PlannerPreview) {
        restore_map_before_build(false)
        if (find_build_route(RoutedMode.canals, p.drag_start)) {
            p.items = place_routed(RoutedMode.canals, p.drag_start, p.tile)
        }
        update_canal_images()
        p.update_land_routing()
    }

    function is_blocked(p : PlannerPreview) : bool {
        let tile = p.tile
        if (is_out_of_money() || !tile.can_start_canal()) {
            return true
        }
        if (p.in_progress) {
            return p.total_cost == 0
        }
        if (tile.has_terrain(TERRAIN_ROAD)) {
            return !tile.can_place_canal_on_road() || tile.is_plaza_or_earthquake()
        }
        return tile.has_terrain(TERRAIN_NOT_CLEAR) && !tile.has_terrain(TERRAIN_FLOODPLAIN)
    }

    function ghost_preview(var p : PlannerPreview) {
        if (self.is_blocked(p)) {
            p.draw_blocked(p.pixel, 1)
        } else {
            p.draw_ghost(p.pixel, p.tile.canal_image())
        }
    }
}
