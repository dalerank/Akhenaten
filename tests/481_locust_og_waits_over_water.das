require tests/animals

// OG figure_locust_action (figure/plagues.c): a locust that waits without a route over water stays alive and goes on
// waiting, a figure that may fly anywhere does not drown.

let LOCUST_WAITING = 120

function first_locust() : int {
    for (id in range(1, 2000)) {
        if (figure_is_valid(id) && figure_get_type(id) == int(FigureType.locust)) {
            return id
        }
    }
    return 0
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(500000)
    check_building_placed(test_farm_place(BuildingType.grain_farm, TERRAIN_FLOODPLAIN), BuildingType.grain_farm)
    for (month in range(1, 13)) {
        if (first_locust() == 0) {
            test_plagues_set_locusts_countdown(-1)
            test_locust_update_month(month)
        }
    }
    let locust = first_locust()
    check(locust != 0, "a locust flies in within a year")
    check_equal(figure_get_action_state(locust), LOCUST_WAITING, "the new locust waits")

    test_figure_set_wait_ticks(locust, 50)
    let tile = figure_get_tile(locust)
    test_make_lake(tile.x, tile.y, 1, 1)
    check(map_terrain_is(tile, TERRAIN_WATER), "water under the locust")
    test_run_ticks(5)
    check(test_figure_is_alive(locust) != 0, "the locust over water is alive")
    check_equal(figure_get_action_state(locust), LOCUST_WAITING, "the locust over water waits")
}
