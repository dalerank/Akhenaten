module ferries shared public

require tests/integral_test public

let RIVER_WIDTH = 5
let RIVER_LENGTH = 5

struct FerryPair {
    north : int
    south : int
}

function try_landing(tiles : array<int2>) : int {
    for (tile in tiles) {
        let id = planner_accepts(tile) ? construct_at(BuildingType.ferry, tile) : 0
        if (id != 0) {
            return id
        }
    }
    return 0
}

function place_ferry_pair() : FerryPair {
    test_reload_city_session()
    test_set_treasury(10000)
    let top = map_center()
    for (y in range(RIVER_LENGTH)) {
        for (x in range(RIVER_WIDTH)) {
            map_tiles_set_water(top + int2(x - RIVER_WIDTH / 2, y))
        }
    }
    map_water_cache_river_tiles()
    map_water_rebuild_shores()
    test_set_scenario_river_points(top.x, top.y + 2, top.x, top.y + 2)
    test_map_routing_update_water()
    check(test_planner_enter_build_mode(BuildingType.ferry), "the ferry mode")
    let bank = top + int2(0, RIVER_LENGTH - 1)
    let pair = FerryPair(north = try_landing([top + int2(-1), top + int2(-2, -1), top + int2(0, -1)]),
        south = try_landing([bank + int2(-1, 0), bank + int2(-2, 0), bank, bank + int2(-1, 1), bank + int2(-2, 1)]))
    test_planner_exit_build_mode()
    if (!check(pair.north != 0 && pair.south != 0, "landings on both banks")) {
        panic("no ferry to test")
    }
    return pair
}
