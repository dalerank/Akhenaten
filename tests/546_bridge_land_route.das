require tests/ferries

function crosses(river : int2) : bool {
    return test_citizen_land_route(river.x, river.y - 1, river.x, river.y + 4)
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    let river = map_center()
    dig_river(int2(0, river.y), int2(map_size().x - 1, river.y + 3))
    fill_river()
    check(!crosses(river), "the way over a river without a bridge")
    check(map_bridge_calculate_valid(river, false), "a place for a bridge")
    check(map_bridge_add(river, false) >= 2, "the bridge")
    check(crosses(river), "the way over the bridge")
}
