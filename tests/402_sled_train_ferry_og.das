require tests/pyramid_crews

[export]
function run_test() {
    var ride = start_ferry_ride()
    let pyramid = place_monument(MUDBRICK, int2(40), 16)
    load_sled(ride.laborer, pyramid, Resource.bricks)
    ride.board()
    check_aboard(ride.laborer, false, "before the ferry")
    ride.sail()
    check_equal(test_figure_get_action(ride.laborer), test_figure_ferry_action(ride.laborer, 1), "the action on the ferry")
    check_aboard(ride.laborer, true, "on the ferry")
    ride.land()
    check_action(ride.laborer, Laborer.to_pyramid, "after the ferry")
    check_aboard(ride.laborer, false, "after the ferry")
    for (member, i in sled_train(ride.laborer), count(1)) {
        check_equal(figure_get_tile(member), figure_get_tile(ride.laborer), "the tile of the member {i} after the ferry")
    }
}
