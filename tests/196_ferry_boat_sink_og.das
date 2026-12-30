require tests/ferries

let SINKING_TICKS = 33

function check_boats(landing, workers : int; sink : bool; what : string) {
    for (action in fixed_array(BoatAction.created, BoatAction.waiting)) {
        test_building_set_workers(landing, FERRY_STAFF)
        let boat = create_boat(landing, action)
        test_building_set_workers(landing, workers)
        test_figure_action_perform(boat)
        check_equal(test_figure_is_dying(boat) == 1, sink, "a {action} boat sinks {what}")
    }
}

function row(boat : int) : int {
    row_ferry_boat(boat)
    return test_figure_get_wait_ticks(boat)
}

[export]
function run_test() {
    let ferry = place_ferry_pair()
    let landing = ferry.north
    for (id in fixed_array(landing, ferry.south)) {
        test_building_set_workers(id, FERRY_STAFF)
    }
    let boat = create_boat(landing, BoatAction.waiting)
    let buyer = board_buyer(landing, boat)
    let boy = create_figure(FigureType.delivery_boy, building_tile(landing) + int2(2, 0))
    test_figure_set_leading(boy, buyer)
    test_building_set_workers(landing, 0)
    test_ferry_boat_sink(boat)
    check_equal(test_figure_is_dying(boat), 1, "the boat sinks without workers")
    check(!is_alive(buyer), "the passenger dies with the boat")
    check(!is_alive(boy), "the boy of the passenger dies with the boat")
    var ticks = 0
    for (_ in range(SINKING_TICKS + 1)) {
        if (test_figure_is_dying(boat) == 1) {
            test_figure_action_perform_dying(boat)
            ticks++
        }
    }
    check(ticks > SINKING_TICKS, "bubbles after the boat has sunk, {ticks} ticks")

    check_boats(landing, FERRY_STAFF, false, "with workers at both landings")
    check_boats(landing, 1, false, "with one worker")
    check_boats(landing, 0, true, "without workers")
    test_building_set_workers(ferry.south, 0)
    check_boats(landing, FERRY_STAFF, true, "when the other landing has no workers")
    let pair = place_ferry_pair()
    test_building_release_slot(pair.south, 1)
    let lonely = pair.north
    check_equal(ferry_partner_id(lonely), 0, "the other landing")
    check_boats(lonely, FERRY_STAFF, true, "without another landing")

    let slow = create_boat(lonely, BoatAction.going)
    test_figure_set_wait_ticks(slow, 0)
    check_equal(row(slow), 0, "the ticks counted with all workers")
    test_building_set_workers(lonely, 0)
    test_figure_set_wait_ticks(slow, 8)
    check_equal(row(slow), 9, "the ticks counted without workers")
    check_equal(row(slow), 10, "the ticks counted without workers when the boat stands still")
}
