require tests/land

function check_canal(canal : array<int2>; flood_progress : int; wet : bool) {
    set_city_floods_flood_progress(flood_progress)
    buildings_update_water_lifts_cycle()
    let end = canal[length(canal) - 1]
    check_equal(count_wet(canal), wet ? length(canal) : 0, "wet tiles of the canal, the flood at {flood_progress}")
    check_equal(map_terrain_is(end, TERRAIN_IRRIGATION_RANGE), wet, "irrigation at the end, the flood at {flood_progress}")
}

[export]
function run_test() {
    start_city()
    let center = map_center()
    for (tile in tile_box(center - int2(2, 3), center + int2(13, 16))) {
        map_terrain_remove(tile, TERRAIN_WATER | TERRAIN_FLOODPLAIN | TERRAIN_CANAL | TERRAIN_TREE | TERRAIN_ROCK)
    }
    for (tile in tile_box(center, center + int2(11, 4))) {
        map_terrain_add(tile, tile.y == center.y ? TERRAIN_WATER : TERRAIN_FLOODPLAIN)
    }
    refresh_floodplain()
    let canal <- tile_box(center + int2(5, 3), center + int2(5, 14))
    for (tile in canal) {
        map_terrain_add(tile, TERRAIN_CANAL)
    }
    check_canal(canal, 30, false)
    check_canal(canal, 28, false)
    check_canal(canal, 27, true)
    check_canal(canal, 30, false)
}
