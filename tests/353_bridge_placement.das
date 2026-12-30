require tests/land

let LOW_BRIDGE = false

function check_refused(start : int2; what : string) {
    check(!map_bridge_calculate_valid(start, LOW_BRIDGE), "a low bridge {what}")
}

[export]
function run_test() {
    let start = start_channel(4)
    check(place_bridge(start, LOW_BRIDGE) >= 2, "a low bridge over 4 tiles")
    check(map_is_bridge(start), "the first tile of the bridge")
    check_equal(map_bridge_type_at(start), 0, "the type of the bridge")
    check_bridge_tile(start, 1, 6)

    let flooded = start_channel(4)
    for (tile in tile_box(flooded - int2(1, 0), flooded + int2(1, 3))) {
        map_terrain_add(tile, TERRAIN_FLOODPLAIN)
    }
    check_refused(flooded, "from a floodplain")

    check(place_bridge(start_channel(5), LOW_BRIDGE) >= 2, "a low bridge over 5 tiles")
    check_refused(start_channel(6), "over 6 tiles")

    let ferry = start_channel(4)
    map_terrain_add(ferry + int2(1), TERRAIN_FERRY_ROUTE)
    check_refused(ferry, "beside a ferry route")
}
