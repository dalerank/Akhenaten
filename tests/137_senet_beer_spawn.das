require tests/integral_test

let SENET_HOUSE = BuildingType.senet_house
let STAFF = 25
let BEER_PER_TRIP = fixed_array(5, 10, 20, 40, 60)

function place_senet_house() : int {
    let id = test_building_place(SENET_HOUSE)
    check_building_placed(id, SENET_HOUSE)
    for (x in range(4)) {
        map_terrain_add(building_tile(id) + int2(x, 4), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_check_kingdome_access()
    test_building_set_workers(id, STAFF)
    building_at(id).has_road_access = true
    return id
}

function remove_walkers() {
    city_remove_figures(int(FigureType.senet_player))
    city_remove_figures(int(FigureType.drunkard))
}

function beer(id : int) : int {
    return building_at(id).stored_resource(Resource.beer)
}

function add_beer(id, amount : int) {
    let stored = beer(id)
    building_at(id).consume_resource(Resource.beer, -amount)
    check_equal(beer(id), stored + amount, "beer in the senet house")
}

function send_walkers(id : int) {
    building_at(id).figure_spawn_delay = 100
    test_building_call(id, "spawn_figure")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let need = BEER_PER_TRIP[difficulty_level()]
    let id = place_senet_house()

    remove_walkers()
    send_walkers(id)
    check_equal(test_count_figures(FigureType.senet_player), 0, "senet players without beer")

    add_beer(id, need)
    let stored = beer(id)
    remove_walkers()
    send_walkers(id)
    check(test_count_figures(FigureType.senet_player) > 0, "a senet player goes out for {need} beer")
    check_equal(beer(id), stored - need, "beer after the senet player")
    check(int(building_at(id).entertainment().juggler_visited) > 0, "the plays are on")

    add_beer(id, need + 5)
    let kept = beer(id)
    send_walkers(id)
    check_equal(beer(id), kept, "beer while the senet player is out")
}
