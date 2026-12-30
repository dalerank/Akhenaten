require tests/land

function count_dikes(low, high : int2) : int {
    var dikes = 0
    for (tile in tile_box(low, high)) {
        dikes += map_terrain_is(tile, TERRAIN_DIKE) ? 1 : 0
    }
    return dikes
}

[export]
function run_test() {
    set_feature(FLOOD_BASINS, true)
    start_city()
    let center = map_center()
    let low = build_flood_basin(22, 3)
    let high = center + int2(2)
    set_feature(FLOOD_BASINS, false)
    check_equal(map_basin_breach_perimeter(3), 0, "dikes breached without basins")
    set_feature(FLOOD_BASINS, true)
    map_basin_rebuild()
    check(map_basin_is_sealed_at(center), "the basin is sealed again")

    let dikes = count_dikes(low, high)
    let breached = map_basin_breach_perimeter(2)
    check(breached >= 1 && breached <= 2, "{breached} dikes are breached")
    check_equal(count_dikes(low, high), dikes - breached, "dikes left")
    check(!map_basin_is_sealed_at(center), "the breached basin is open")
    check_equal(map_basin_id_at(center), 0, "the breached basin")

    city_set_current_overlay(Overlay.flood_basin)
    check_equal(city_get_current_overlay(), Overlay.flood_basin, "the overlay of the basins")
    check_not_equal(string(city_get_overlay_title(int(Overlay.flood_basin))), "", "the title of the overlay")
    city_set_current_overlay(Overlay.none)
}
