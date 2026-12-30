module ferries shared public

require tests/integral_test public

let RIVER_WIDTH = 5
let RIVER_LENGTH = 5
let FERRY_STAFF = 8

enum BoatAction {
    created = 0
    going = 1
    returning = 3
    waiting = 4
}

struct FerryPair {
    north : int
    south : int
}

function dig_river(from, to : int2) {
    for (y in range(from.y, to.y + 1)) {
        for (x in range(from.x, to.x + 1)) {
            map_tiles_set_water(int2(x, y))
        }
    }
}

function fill_river() {
    map_water_cache_river_tiles()
    map_water_rebuild_shores()
    test_map_routing_update_water()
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
    dig_river(top - int2(RIVER_WIDTH / 2, 0), top + int2(RIVER_WIDTH / 2, RIVER_LENGTH - 1))
    fill_river()
    test_set_scenario_river_points(top.x, top.y + 2, top.x, top.y + 2)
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

function create_boat(landing : int; action : BoatAction) : int {
    let dock = ferry_dock_tile(*building_at(landing))
    let boat = create_figure(FigureType.ferry_boat, int2(dock.x, dock.y))
    test_figure_set_home(boat, landing)
    test_building_set_figure_slot(landing, int(BuildingSlot.boat), boat)
    test_figure_set_action(boat, int(action))
    return boat
}

function board_buyer(landing, boat : int) : int {
    let buyer = create_figure(FigureType.market_buyer, building_tile(landing) + int2(1, 0))
    check(test_ferry_boat_board_passenger(boat, buyer) != 0, "a buyer boards the boat")
    check(test_ferry_boat_passenger_count(boat) >= 1, "passengers of the boat")
    return buyer
}
