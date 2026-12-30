require tests/land

[export]
function run_test() {
    start_city()
    let lift = place_water_lift()
    let corner = building_tile(lift)
    building_at(lift).has_water_access = uint8(0)
    let canal = corner - int2(1, 0)
    map_terrain_add(canal, TERRAIN_CANAL)
    map_canal_fill_from_offset(canal)
    check_equal(building_at(lift).has_water_access, 2, "the water of a lift beside a full canal")

    buildings_update_water_lifts_cycle()
    check(int(building_at(lift).has_water_access) > 0, "the lift has water")
    var irrigated = 0
    for (tile in tile_box(corner - int2(2), corner + int2(3))) {
        if (!map_terrain_is(tile, TERRAIN_WATER | TERRAIN_BUILDING) && map_terrain_is(tile, TERRAIN_IRRIGATION_RANGE)) {
            irrigated++
        }
    }
    check(irrigated > 0, "irrigated land near the lift")
}
