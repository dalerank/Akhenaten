require tests/integral_test

let ZOO = BuildingType.zoo
let FEED = fixed_array(Resource.straw, Resource.gamemeat)
let STOCK = 100
let TRIP_COST = fixed_array(20, 20, 20, 40, 60)
let TICKS_TO_SPAWN = 700
let TICKS_WITHOUT_FEED = 200

function place_zoo() : int {
    check_equal(building_static_building_size(ZOO), 6, "the size of a zoo")
    for (feed in FEED) {
        city_resource_set_produce(int(feed), true)
    }
    let id = test_building_place(ZOO)
    check_building_placed(id, ZOO)
    for (x in range(6)) {
        map_terrain_add(building_tile(id) + int2(x, 6), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_check_kingdome_access()
    return id
}

function keeper_goes_out(id, ticks : int) : bool {
    city_remove_figures(int(FigureType.zookeeper))
    for (_ in range(ticks)) {
        building_at(id).has_road_access = true
        test_building_set_workers(id, int(building_at(id).max_workers))
        test_run_ticks(1)
        if (test_count_figures(FigureType.zookeeper) > 0) {
            return true
        }
    }
    return false
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(50000)
    let id = place_zoo()

    for (feed in FEED) {
        building_at(id).consume_resource(feed, -STOCK)
        check_equal(building_at(id).stored_resource(feed), STOCK, "{feed} in the zoo")
    }
    building_at(id).figure_spawn_delay = 0
    check(keeper_goes_out(id, TICKS_TO_SPAWN), "a zookeeper goes out")
    for (feed in FEED) {
        check_equal(building_at(id).stored_resource(feed), STOCK - TRIP_COST[difficulty_level()], "{feed} after one trip")
    }
    check_equal(building_at(id).entertainment().juggler_visited, 0, "the show days of a zoo")

    for (feed in FEED) {
        building_at(id).consume_resource(feed, building_at(id).stored_resource(feed))
    }
    check(!keeper_goes_out(id, TICKS_WITHOUT_FEED), "no zookeeper without feed")
}
