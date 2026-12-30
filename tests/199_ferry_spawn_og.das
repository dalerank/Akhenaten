require tests/ferries

let STAFF = 5
let BOAT_SLOT = int(BuildingSlot.boat)
let DAYS = 3

function boat_after_day(landing : int) : int {
    test_building_call(landing, "spawn_figure")
    return test_building_figure_id(landing, BOAT_SLOT)
}

function check_starts(boat : int; want : BoatAction; what : string) {
    check_equal(test_figure_get_action(boat), int(BoatAction.created), "the action of a new boat {what}")
    test_figure_action_perform(boat)
    check_equal(test_figure_is_dying(boat), 0, "the boat sinks {what}")
    check_equal(test_figure_get_action(boat), int(want), "the action of the boat {what}")
}

[export]
function run_test() {
    let pair = place_ferry_pair()
    let landing = pair.north
    check_equal(ferry_partner_id(landing), pair.south, "the landing across the river")
    check_equal(ferry_partner_id(pair.south), landing, "the landing on this bank")
    test_building_set_workers(landing, STAFF)
    test_building_set_workers(pair.south, STAFF)
    test_building_force_road_access(landing)
    building_at(landing).figure_spawn_delay = 0
    for (day in range(1, DAYS + 1)) {
        check_equal(boat_after_day(landing), 0, "the boat on day {day}")
        check_equal(building_at(landing).figure_spawn_delay, day, "the days counted")
    }
    let boat = boat_after_day(landing)
    check(boat != 0, "the boat on day {DAYS + 1}")
    check_equal(building_at(landing).figure_spawn_delay, 0, "the days after the boat has left")

    check_starts(boat, BoatAction.returning, "without passengers")
    test_figure_set_action(boat, int(BoatAction.created))
    board_buyer(landing, boat)
    check_starts(boat, BoatAction.going, "with a passenger")
}
