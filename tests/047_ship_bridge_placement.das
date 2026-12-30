require tests/land

let SHIP_BRIDGE = true
let LOW_BRIDGE = false

[export]
function run_test() {
    let short_channel = start_channel(4)
    check(!map_bridge_calculate_valid(short_channel, SHIP_BRIDGE), "a ship bridge of 4 tiles")
    check(map_bridge_calculate_valid(short_channel, LOW_BRIDGE), "a low bridge of 4 tiles")

    let start = start_channel(6)
    check(place_bridge(start, SHIP_BRIDGE) >= 5, "a ship bridge over 6 tiles")
    check_bridge_tile(start, 7, 15)

    let long_channel = start_channel(10)
    check(!map_bridge_calculate_valid(long_channel, LOW_BRIDGE), "a low bridge of 10 tiles")
    check(place_bridge(long_channel, SHIP_BRIDGE) >= 5, "a ship bridge over 10 tiles")
}
