require tests/integral_test

// The strong tower (id 173 of the original): cost by difficulty, laborers, risks and the labor seeker limit; a staffed one
// asks for a sentry.

let TOWER = BuildingType.tower
let STAFF = 20
let COST = fixed_array(50, 80, 100, 150, 300)

[export]
function run_test() {
    check_equal(int(TOWER), 173, "the id of the strong tower")
    for (difficulty, cost in count(), COST) {
        check_equal(test_building_dcy(TOWER, "cost", difficulty), cost, "cost at difficulty {difficulty}")
    }
    check_equal(test_building_dcy(TOWER, "laborers", 0), STAFF, "laborers")
    check_equal(test_building_dcy(TOWER, "fire_risk", 0), 4, "fire risk")
    check_equal(test_building_dcy(TOWER, "damage_risk", 0), 4, "damage risk")
    check_equal(int(building_params(TOWER).min_houses_coverage), 50, "the houses for a labor seeker")

    test_reload_city_session()
    test_set_treasury(100000)
    let road = map_center() - int2(1, 0)
    test_make_road(road.x, road.y)
    let tower = create_building(TOWER, map_center())
    check_equal(building_type(tower), int(TOWER), "the type of the created tower")
    test_tower_sentry_request_clear()
    test_building_set_workers(tower, STAFF)
    test_building_set_road_access(tower, road.x, road.y)
    test_buildings_generate_figures()
    check(test_tower_sentry_request_get() > 0, "the request for a sentry")
}
