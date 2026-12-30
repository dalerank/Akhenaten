require tests/land

let FARM = BuildingType.grain_farm

function run_inundation(direction : int) {
    set_city_floods_fticks(25 * 40)
    for (row in range(30)) {
        map_floodplain_update_inundation(row, direction)
    }
}

function start_nile_city() {
    start_city()
    let center = map_center()
    for (tile in tile_box(center + int2(0, -2), center + int2(9, 4))) {
        let is_river = tile.y == center.y
        map_terrain_remove(tile, TERRAIN_WATER | TERRAIN_FLOODPLAIN)
        map_terrain_add(tile, is_river ? TERRAIN_WATER : TERRAIN_FLOODPLAIN)
    }
    refresh_floodplain()
}

function check_free_site(corner : int2) {
    var fertile = 0
    for (tile in tile_box(corner, corner + int2(2))) {
        check_equal(building_at(tile.x, tile.y), 0, "a building at {tile} after the demolition")
        check(!map_has_figure_at(tile), "no figure at {tile} after the demolition")
        fertile += map_terrain_is(tile, TERRAIN_MEADOW | TERRAIN_FLOODPLAIN) ? 1 : 0
    }
    check(fertile >= 4, "{fertile} fertile tiles after the demolition")
}

function check_farm(farm : int; tile : int2; flooded : bool) {
    check_equal(map_terrain_is(tile, TERRAIN_WATER), flooded, "water on the farm")
    check_equal(map_terrain_is(tile, TERRAIN_BUILDING), !flooded, "the building of the farm on the map")
    check_equal(building_at(tile.x, tile.y), farm, "the farm on its tile")
}

[export]
function run_test() {
    set_feature("gameplay_change_immediate_delete", true)
    start_nile_city()
    let tile = map_center() + int2(2, -1)
    let farm = create_building(FARM, tile)
    check_equal(building_at(tile.x, tile.y), farm, "the farm on its tile")

    run_inundation(1)
    check_farm(farm, tile, true)
    run_inundation(-1)
    check_farm(farm, tile, false)

    run_inundation(1)
    drag_build(BuildingType.clear_land, tile, tile)
    check_equal(building_at(tile.x, tile.y), farm, "a flooded farm after the demolition")
    run_inundation(-1)
    drag_build(BuildingType.clear_land, tile, tile)
    check_free_site(tile)

    let rebuilt = create_building(FARM, tile)
    check_equal(building_at(tile.x, tile.y), rebuilt, "the rebuilt farm on its tile")
}
