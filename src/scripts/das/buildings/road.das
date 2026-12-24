module road

require routed

struct Config {
    route_limit : int = 400
    turns : int[4] = fixed_array(0, 2, 6, 4)
}

let settings = Config()

struct RoadLook {
    blocked : bool
    image : int
}

[building(type=road)]
struct Road : RoutedBuilding {
    function config(var p : building_static_params) {
        self.routed_config(p)
        with (p) {
            hide_in_debug = true
            cost.set(1, 2, 5, 10, 15)
        }
    }

    function add_next_tile(var p : PlannerPreview; tile : Tile; distance : int) : bool {
        let straight = tile.direction_to(p.drag_start) / 2 * 2
        for (turn in settings.turns) {
            let next = tile.neighbour((straight + turn) % 8)
            let left = next.routing_distance()
            if (left > 0 && left < distance) {
                p.add_path_tile(next)
                return true
            }
        }
        return false
    }

    function trace_path(var p : PlannerPreview) : bool {
        p.add_path_tile(p.tile)
        for (_step in range(1, settings.route_limit)) {
            let tile = p.path_tile(p.path_length - 1)
            let distance = tile.routing_distance()
            if (distance <= 0) {
                break
            }
            if (tile == p.drag_start) {
                return true
            }
            if (!self.add_next_tile(p, tile, distance)) {
                break
            }
        }
        p.clear_path()
        return false
    }

    function can_construction_start(var p : PlannerPreview) {
        p.allow = find_build_route(RoutedMode.road, p.drag_start)
    }

    function construction_update(var p : PlannerPreview) {
        restore_map_before_build(false)
        p.clear_path()
        if (!find_build_route(RoutedMode.road, p.drag_start) || !self.trace_path(p)) {
            return
        }
        p.items = place_routed(RoutedMode.road, p.drag_start, p.tile)
        if (game_feature("gameui_road_preview_in_map_order")) {
            for (i in range(p.path_length)) {
                p.path_tile(i).add_terrain(TERRAIN_PLANER_FUTURE)
            }
        }
    }

    function construction_place(var p : PlannerPreview) {
        restore_map_before_build(false)
        if (p.tile.has_terrain(TERRAIN_BUILDING) || !find_build_route(RoutedMode.road, p.drag_start)) {
            return
        }
        p.items = place_routed(RoutedMode.road, p.drag_start, p.tile)
        p.update_land_routing()
    }

    function path_touches(p : PlannerPreview; tile : Tile; step : int2) : bool {
        for (i in range(p.path_length)) {
            let other = p.path_tile(i)
            if (other == tile + step || other == tile + -step) {
                return true
            }
        }
        return false
    }

    function look(p : PlannerPreview; tile : Tile; on_path : bool) : RoadLook {
        let no_money = is_out_of_money()
        if (on_path && tile.has_terrain(TERRAIN_ROAD)) {
            return RoadLook(blocked = no_money, image = tile.image())
        }
        if (tile.has_terrain(TERRAIN_CANAL)) {
            if (!tile.can_place_road_under_canal()) {
                return RoadLook(blocked = true)
            }
            return RoadLook(blocked = no_money, image = tile.canal_with_road_image())
        }
        if (tile.has_terrain(TERRAIN_ROAD_BLOCKED)) {
            return RoadLook(blocked = true)
        }

        let along_x = tile.has_adjacent_x(TERRAIN_ROAD) || (on_path && self.path_touches(p, tile, int2(1, 0)))
        let along_y = tile.has_adjacent_y(TERRAIN_ROAD) || (on_path && self.path_touches(p, tile, int2(0, 1)))
        let image = dirt_road_image() + (along_x && !along_y ? 1 : 0)
        if (tile.has_terrain(TERRAIN_FLOODPLAIN)) {
            return RoadLook(blocked = no_money || tile.has_terrain(TERRAIN_WATER), image = image)
        }
        if (!tile.has_adjacent(TERRAIN_FLOODPLAIN)) {
            return RoadLook(blocked = no_money, image = image)
        }
        if (tile.count_adjacent(TERRAIN_FLOODPLAIN) != 1) {
            return RoadLook(blocked = true)
        }

        let shore_x = tile.has_adjacent_x(TERRAIN_FLOODPLAIN)
        let shore_y = tile.has_adjacent_y(TERRAIN_FLOODPLAIN)
        let beside_shore = (shore_x && tile.has_adjacent_y(TERRAIN_ROAD)) || (shore_y && tile.has_adjacent_x(TERRAIN_ROAD))
        return RoadLook(blocked = no_money || beside_shore, image = shore_x ? image + 1 : image)
    }

    function draw_tile(var p : PlannerPreview; tile : Tile; on_path : bool) {
        let road = self.look(p, tile, on_path)
        if (road.blocked) {
            p.draw_blocked(tile.pixel(), 1)
        } elif (!on_path || !game_feature("gameui_road_preview_in_map_order")) {
            p.draw_ghost(tile.pixel(), road.image)
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        if (!p.in_progress || p.path_length == 0) {
            self.draw_tile(p, p.tile, false)
            return
        }
        for (i in range(p.path_length)) {
            self.draw_tile(p, p.path_tile(i), true)
        }
    }
}
