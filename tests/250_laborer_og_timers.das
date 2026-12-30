require tests/pyramid_crews

let LOADING_TICKS = 5
let DELIVERED_TICKS = 43

[export]
function run_test() {
    var crew = start_delivery(MUDBRICK)
    check(ticks_until(60) { return in_action(crew.laborer, Laborer.at_yard); } > 0, "the laborer reaches the yard")
    let ticks = ticks_until(60) { return !in_action(crew.laborer, Laborer.at_yard); }
    check_equal(ticks, LOADING_TICKS, "the ticks of the loading")
    check_action(crew.laborer, Laborer.sled_at_ramp, "after the loading")

    check(test_storage_yard_add_resource(crew.yard, Resource.bricks, LOAD), "the yard takes bricks")
    crew.send_laborer(crew.tile + int2(0, 3))
    test_figure_set_action(crew.laborer, int(Laborer.delivered))
    test_figure_set_wait_ticks(crew.laborer, 0)
    check_equal(ticks_until(60) { return !in_action(crew.laborer, Laborer.delivered); }, DELIVERED_TICKS,
        "the ticks after the delivery")
}
