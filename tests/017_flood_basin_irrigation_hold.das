require tests/land

function run_cycles(count : int) {
    for (_ in range(count)) {
        buildings_update_water_lifts_cycle()
    }
}

function is_irrigated(tile : int2) : bool {
    return map_terrain_is(tile, TERRAIN_IRRIGATION_RANGE)
}

function check_held_water(inside, outside : int2) {
    map_terrain_add(inside, TERRAIN_CANAL)
    map_terrain_add(outside, TERRAIN_CANAL)
    run_cycles(1)
    map_canal_fill_from_offset(inside)
    map_canal_fill_from_offset(outside)
    run_cycles(1)
    check_equal(map_canal_at(outside), 0, "water outside of the basin after a cycle")
    check(map_canal_at(inside) > 0, "the basin holds its water after a cycle")
    check(is_irrigated(inside), "the held water irrigates")
    run_cycles(3)
    check(map_canal_at(inside) > 0, "the basin holds its water after 4 cycles")
    run_cycles(8)
    check_equal(map_canal_at(inside), 0, "water in the basin after 12 cycles")

    set_feature(FLOOD_BASINS, false)
    run_cycles(1)
    map_canal_fill_from_offset(inside)
    run_cycles(1)
    check_equal(map_canal_at(inside), 0, "water of a canal without basins")
    set_feature(FLOOD_BASINS, true)
    map_terrain_remove(inside, TERRAIN_CANAL)
    map_terrain_remove(outside, TERRAIN_CANAL)
}

function check_dikes_stop_irrigation(inside, near_dike : int2) {
    let feed = near_dike + int2(1, 0)
    let across = near_dike - int2(2, 0)
    map_terrain_add(near_dike, TERRAIN_CANAL)
    map_terrain_add(feed, TERRAIN_CANAL)
    run_cycles(1)
    map_canal_fill_from_offset(feed)
    check(map_canal_at(near_dike) > 0, "water at the dike")
    check(is_irrigated(near_dike), "irrigation at the dike")
    check(!is_irrigated(across), "irrigation across the dike")
    irrigation_value_update()
    check(irrigation_value_get(near_dike) > 0, "the irrigation value at the dike")
    check(irrigation_value_get(across) <= 0, "the irrigation value across the dike")

    set_feature(FLOOD_BASINS, false)
    run_cycles(1)
    map_canal_fill_from_offset(feed)
    check(is_irrigated(across), "irrigation across the dike without basins")
    check_equal(map_basin_id_at(inside), 0, "the basin without basins")
    set_feature(FLOOD_BASINS, true)
    check(map_basin_is_sealed_at(inside), "the basin is sealed again")
    check(!is_irrigated(across), "irrigation across the dike with basins again")
    check(is_irrigated(near_dike), "irrigation at the dike with basins again")
}

[export]
function run_test() {
    set_feature(FLOOD_BASINS, true)
    start_city()
    let low = build_flood_basin(24, 4)
    let outside = low - int2(3)
    check_equal(map_basin_id_at(outside), 0, "the basin outside of the dikes")
    check_held_water(map_center(), outside)
    check_dikes_stop_irrigation(map_center(), int2(low.x + 1, map_center().y))
}
