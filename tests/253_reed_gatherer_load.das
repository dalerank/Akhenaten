require tests/integral_test

// OG reed gatherer load: a gatherer brings 50 reeds home (ANIMAL_RULE_REED_GATHERER_REEDS_LOAD);
// the building's storage check counts gatherers by the same load.

let REEDS_LOAD = 50
let MAX_TICKS = 64

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)

    let hut = test_building_place(BuildingType.reed_gatherer)
    if (!check(hut != 0, "the reed gatherer's hut")) {
        return
    }
    let road = building_tile(hut) + int2(2, 0)
    map_terrain_add(road, TERRAIN_ROAD)
    map_terrain_add(road + int2(1, 0), TERRAIN_ROAD)
    test_building_set_road_access(hut, road.x, road.y)
    test_map_routing_update_land()

    let gatherer = test_figure_create(FigureType.reed_gatherer, road.x, road.y)
    if (!check(gatherer != 0, "the gatherer")) {
        return
    }
    test_figure_set_home(gatherer, hut)
    test_figure_set_action(gatherer, int(ReedGathererAction.return_home))
    let before = building_at(hut).stored_resource(Resource.reeds)
    for (_ in range(MAX_TICKS)) {
        if (test_figure_is_alive(gatherer) != 0 && building_at(hut).stored_resource(Resource.reeds) == before) {
            test_figure_action_perform(gatherer)
        }
    }
    check_equal(building_at(hut).stored_resource(Resource.reeds) - before, REEDS_LOAD, "reeds brought home")
}
