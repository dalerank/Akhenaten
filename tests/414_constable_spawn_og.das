require tests/integral_test

// OG police station (spawn_service_walker): 0, 1, 3, 7 or 15 days between constables by worker %, a labor seeker below 101
// houses, no weapons, one constable at a time, who starts in the action service_created.

let STATION = BuildingType.police_station
let CONSTABLE = FigureType.constable
let STAFF = 6
let SERVICE_CREATED = 70
let FIRST_DAY = fixed_array(16, 8, 4, 0, 2, 1)

function send_constables_home(station, workers : int) {
    city_remove_figures(int(CONSTABLE))
    test_figures_update()
    test_building_set_workers(station, workers)
    building_at(station).figure_spawn_delay = 0
}

function day_of_constable(station, workers : int) : int {
    send_constables_home(station, workers)
    for (day in range(1, 41)) {
        test_building_spawn_figure(station)
        if (test_count_figures(CONSTABLE) > 0) {
            return day
        }
    }
    return 0
}

function place_station() : int {
    let station = test_building_place(STATION)
    check_building_placed(station, STATION)
    let road = building_tile(station) + int2(0, 1)
    for (x in range(-1, 3)) {
        map_terrain_add(road + int2(x, 0), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_building_set_road_access(station, road.x, road.y)
    return station
}

[export]
function run_test() {
    set_feature("gameplay_enhanced_walker_spawn_boost", false)
    test_reload_city_session()
    test_set_treasury(100000)
    check_equal(int(building_params(STATION).min_houses_coverage), 100, "the houses for a labor seeker")

    let station = place_station()
    for (day, workers in FIRST_DAY, range(1, STAFF + 1)) {
        if (day != 0) {
            check_equal(day_of_constable(station, workers), day, "the day of the constable with {workers} workers")
        }
    }
    check_equal(day_of_constable(station, 0), 0, "the day of the constable without workers")

    check_equal(day_of_constable(station, STAFF), 1, "the day of the constable with all workers")
    let constable = test_building_figure_id(station, int(BuildingSlot.service))
    if (check(constable != 0, "a constable in the service slot")) {
        check_equal(figure_get_type(constable), int(CONSTABLE), "the walker in the service slot")
        check_equal(figure_get_action_state(constable), SERVICE_CREATED, "the first action of the constable")
    }
    check_equal(building_at(station).stored_resource(Resource.weapons), 0, "weapons")
    for (_ in range(10)) {
        test_building_spawn_figure(station)
    }
    check_equal(test_count_figures(CONSTABLE), 1, "constables at a time")
}
