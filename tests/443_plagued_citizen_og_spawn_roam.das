require tests/plague

let SICK_TICKS = 500
let ROAD_RADIUS = 2

function start_outbreak() : int {
    test_run_console_command("plague_start 40")
    let carriers <- figures_of(CARRIER)
    check_equal(length(carriers), 1, "carriers of an outbreak")
    return carriers[0]
}

function check_goes_to_road(carrier : int; home : int2) {
    test_figure_action_perform(carrier)
    check_equal(test_figure_get_action(carrier), int(CarrierAction.going_to_road), "the action after a tick")
    check_equal(test_figure_is_visible(carrier), 0, "the carrier is seen on the way to the road")
    let road = figure_get_destination_tile(carrier)
    check(map_terrain_is(road, TERRAIN_ROAD), "the carrier goes to a road")
    check(abs(road.x - home.x) <= ROAD_RADIUS && abs(road.y - home.y) <= ROAD_RADIUS, "the road {road} is near {home}")
    for (_ in range(200)) {
        if (test_figure_get_action(carrier) == int(CarrierAction.going_to_road)) {
            test_figure_action_perform(carrier)
        }
    }
    check_equal(test_figure_get_action(carrier), int(CarrierAction.roaming), "the action on the road")
    check_equal(figure_get_tile(carrier), road, "the tile of the carrier on the road")
}

function ticks_to_live(carrier : int) : int {
    for (tick in range(SICK_TICKS + 100)) {
        if (!figure_is_valid(carrier)) {
            return tick
        }
        test_figure_action_perform(carrier)
    }
    return -1
}

[export]
function run_test() {
    start_plague_city()
    let road = map_center()
    place_road(road, road + int2(8, 0))
    let west = build_lived_hut(road + int2(1, -1), 20)
    let east = build_lived_hut(road + int2(7, -1), 20)
    let healthy = build_lived_hut(road + int2(4, 1), 0)
    let empty = build_lived_hut(road + int2(5, 1), 0)
    let carrier = start_outbreak()
    test_house_set_population(healthy, 20)
    let home = figure_get_home_building_id(carrier)
    check(home == west || home == east, "the carrier comes from a sick house, {home}")
    check_equal(figure_get_tile(carrier), building_tile(home), "the tile of the carrier")
    check_equal(test_figure_get_action(carrier), int(CarrierAction.created), "the action of a new carrier")
    check_equal(test_figure_get_wait_ticks(carrier), SICK_TICKS, "the ticks a carrier is sick")

    check_goes_to_road(carrier, building_tile(home))
    check_equal(ticks_to_live(carrier), SICK_TICKS, "the ticks a carrier roams")
    check_equal(test_building_has_plague(healthy), 1, "the inhabited house has the plague")
    check_equal(test_building_has_plague(empty), 0, "the empty house has the plague")

    start_plague_city()
    build_lived_hut(map_center(), 20)
    let lost = start_outbreak()
    test_figure_action_perform(lost)
    check(!figure_is_valid(lost), "the carrier of a house without a road is gone")
}
