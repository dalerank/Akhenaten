module land shared public

require tests/integral_test public

let FLOOD_BASINS = "gameplay_enhanced_flood_basins"

function start_city(funds : int = 10000) {
    test_reload_city_session()
    test_set_treasury(funds)
}

function tile_at(place : int2) : Tile {
    return Tile(place.x, place.y)
}

function tile_box(low, high : int2) : array<int2> {
    var tiles : array<int2>
    for (y in range(low.y, high.y + 1)) {
        for (x in range(low.x, high.x + 1)) {
            tiles.push(int2(x, y))
        }
    }
    return <- tiles
}

function check_terrain(tiles : array<int2>; mask : int; what : string) {
    for (tile in tiles) {
        check(map_terrain_is(tile, mask), "{what} at {tile}")
    }
}

function drag_build(kind : BuildingType; from, to : int2) {
    check(test_planner_enter_build_mode(kind), "the build mode of {kind}")
    city_planner_update(to.x, to.y)
    construct(from, to)
    test_planner_exit_build_mode()
}

function drag_route(kind : BuildingType; mode : RoutedMode; from, to : int2) {
    check(find_build_route(mode, tile_at(from)), "{kind} can start at {from}")
    drag_build(kind, from, to)
}

function clear_and_undo(tile : int2; mask : int; what : string) {
    drag_build(BuildingType.clear_land, tile, tile)
    check(!map_terrain_is(tile, mask), "{what} is cleared")
    check_equal(map_wall_material(tile), int(WallMaterial.none), "the wall material of the cleared tile")
    check(ui_game_can_undo(), "the clearing of {what} can be undone")
    ui_game_undo_perform()
    check(map_terrain_is(tile, mask), "{what} is back after the undo")
}

function lay_road(tile : int2) {
    check(find_build_route(RoutedMode.road, tile_at(tile)), "a road can start at {tile}")
    place_routed(RoutedMode.road, tile_at(tile), tile_at(tile))
    check(map_terrain_is(tile, TERRAIN_ROAD), "a road at {tile}")
}

function refresh_floodplain() {
    map_water_cache_river_tiles()
    let width = map_floodplain_rebuild_rows()
    map_floodplain_rebuild_shores()
    set_city_floods_floodplain_width(width)
    set_city_floods_has_floodplains(width > 0)
    check(width > 0, "the floodplain has rows")
}

function add_dikes(low, high : int2) {
    for (tile in tile_box(low, high)) {
        if (tile.x == low.x || tile.x == high.x || tile.y == low.y || tile.y == high.y) {
            map_terrain_add(tile, TERRAIN_DIKE)
        }
    }
}

function build_flood_basin(floodplain, reach : int) : int2 {
    let low = map_center() - int2(reach)
    test_prepare_terrain_patch(map_center(), floodplain, TERRAIN_FLOODPLAIN)
    add_dikes(low, map_center() + int2(reach - 1))
    map_basin_rebuild()
    check(map_basin_is_sealed_at(map_center()), "the basin is sealed")
    return low
}

function count_wet(canal : array<int2>) : int {
    var wet = 0
    for (tile in canal) {
        wet += map_canal_at(tile) > 0 ? 1 : 0
    }
    return wet
}

function place_water_lift() : int {
    let center = map_center()
    for (tile in tile_box(center - int2(2, 0), center + int2(1, 1))) {
        map_terrain_add(tile, TERRAIN_WATER)
    }
    map_water_rebuild_shores()
    let lift = test_building_place(BuildingType.water_lift, center - int2(1))
    check_building_placed(lift, BuildingType.water_lift)
    test_building_set_workers(lift, 8)
    return lift
}

function place_farm(kind : BuildingType; center : int2; soil : int) : int {
    test_prepare_terrain_patch(center, 5, soil)
    let farm = test_building_place(kind, center - int2(1))
    check_building_placed(farm, kind)
    return farm
}

function farm_tiles(farm : int) : array<int2> {
    return <- tile_box(building_tile(farm), building_tile(farm) + int2(2))
}

function set_farm_fertility(farm, fertility : int) {
    for (tile in farm_tiles(farm)) {
        map_set_fertility_at(tile, fertility)
    }
}

function check_irrigation(farm : int) {
    check(!building_farm_is_irrigated(farm), "the farm {farm} is dry")
    for (tile in farm_tiles(farm)) {
        map_terrain_add(tile, TERRAIN_IRRIGATION_RANGE)
    }
    check(building_farm_is_irrigated(farm), "the farm {farm} is irrigated")
}

function start_channel(length : int) : int2 {
    start_city()
    let start = map_center()
    for (tile in tile_box(start - int2(1, 0), start + int2(1, length - 1))) {
        map_tiles_set_water(tile)
    }
    map_water_cache_river_tiles()
    map_water_rebuild_shores()
    test_map_routing_update_water()
    return start
}

function place_bridge(start : int2; is_ship_bridge : bool) : int {
    check(map_bridge_calculate_valid(start, is_ship_bridge), "a bridge fits at {start}")
    return map_bridge_add(start, is_ship_bridge)
}

function check_bridge_tile(tile : int2; first_part, last_part : int) {
    let part = map_bridge_part_at(tile)
    check(part >= first_part && part <= last_part, "the part {part} of the bridge")
    check(map_terrain_is(tile, TERRAIN_ROAD), "a road on the bridge")
    check(map_terrain_is(tile, TERRAIN_WATER), "water under the bridge")
    check(map_routing_citizen_is_road(tile), "citizens walk over the bridge")
}

function create_fishing_spots() : array<int> {
    start_city()
    city_resource_set_produce(int(Resource.fish), true)
    city_remove_figures(int(FigureType.seagulls))
    city_remove_figures(int(FigureType.fishing_point))
    test_clear_scenario_fishing_points()
    test_set_scenario_fishing_point(0, 12, 14)
    test_set_scenario_fishing_point(1, 20, 22)
    test_fishing_points_create()
    return <- figures_of(FigureType.fishing_point)
}

function check_walls(tiles : array<int2>; kind : BuildingType; material : WallMaterial) {
    for (tile in tiles) {
        check(map_terrain_is(tile, TERRAIN_WALL), "a wall at {tile}")
        check_equal(map_wall_material(tile), int(material), "the material of the wall at {tile}")
        check_equal(map_wall_building_type(tile), int(kind), "the kind of the wall at {tile}")
    }
}

function check_wall_segment(kind : BuildingType; material : WallMaterial; others : array<BuildingType>) {
    let from = map_center()
    let to = from + int2(0, 5)
    let tiles <- tile_box(from, to)
    drag_route(BuildingType.mud_wall, RoutedMode.wall, from, to)
    check_walls(tiles, BuildingType.mud_wall, WallMaterial.mud)
    drag_route(kind, RoutedMode.wall, from, from)
    check_walls(tiles, BuildingType.mud_wall, WallMaterial.mud)
    drag_build(BuildingType.clear_land, from, to)
    for (tile in tiles) {
        check(!map_terrain_is(tile, TERRAIN_WALL), "the wall at {tile} is cleared")
    }

    drag_route(kind, RoutedMode.wall, from, to)
    check_walls(tiles, kind, material)
    clear_and_undo(from, TERRAIN_WALL, "the wall")
    check_walls(tiles, kind, material)
    for (other in others) {
        drag_route(other, RoutedMode.wall, from, from)
        check_walls(tiles, kind, material)
    }
}
