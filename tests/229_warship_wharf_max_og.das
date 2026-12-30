require tests/ships

// OG: a city has at most 6 warship wharves, and each needs a shore that ships reach from the river.

let WHARF = BuildingType.warship_wharf
let MOST_WHARVES = 6

function start_shore() : int2 {
    test_reload_city_session()
    test_set_treasury(100000)
    test_prepare_shoreline_patch(map_center(), 7, 3)
    return map_center() - int2(1, 2)
}

[export]
function run_test() {
    var shore = start_shore()
    check_equal(test_placement(WHARF, shore), CAN_PLACE, "the first wharf on the shore")
    for (i in range(MOST_WHARVES)) {
        create_building(WHARF, int2(20 + i * 4, 20))
    }
    check(city_count_total_buildings(int(WHARF)) >= MOST_WHARVES, "wharves of the city")
    check_equal(test_placement(WHARF, shore), CAN_NOT_PLACE, "one more wharf")

    shore = start_shore()
    set_river(int2(-1), int2(-1))
    check_equal(test_placement(WHARF, shore), CAN_NOT_PLACE, "a wharf on a lake without a river")
}
