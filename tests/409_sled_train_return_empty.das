require tests/pyramid_crews
require math

let RETURN = "gameplay_change_sled_return_empty"
let SAVE = "409_sled_return"

function start_return(return_empty : bool) : ClayHaul {
    var clay = start_clay_haul(true)
    set_feature(CLAY_DELIVERY, true)
    set_feature(RETURN, return_empty)
    clay.haul()
    return clay
}

function wait_for_return(laborer : int) {
    wait_for_delivery(laborer)
    check(ticks_until(200) { return in_action(laborer, Laborer.sled_return); } > 0, "the laborer pulls the sled back")
    check_train(laborer, "on the way back")
}

function check_no_return() {
    let laborer = start_return(false).laborer
    wait_for_delivery(laborer)
    check(ticks_until(200) { return !in_action(laborer, Laborer.delivered); } > 0, "the rest after the delivery ends")
    test_figures_update()
    check(!in_action(laborer, Laborer.sled_return), "the laborer goes back without a sled")
    check_no_sleds("after the delivery with the option off")
}

function check_return() {
    let laborer = start_return(true).laborer
    let yard_tile = figure_get_tile(laborer)
    wait_for_return(laborer)
    test_figures_update()
    check_equal(string(figure_get_anim_key(last_sled(laborer))), "empty", "the image of the sled on the way back")

    let start = figure_get_tile(laborer)
    let ticks = ticks_until(400) {
        let way = figure_get_tile(laborer) - start
        return max(abs(way.x), abs(way.y)) == 3
    }
    check(ticks > 0, "the laborer goes three tiles")
    check_action(laborer, Laborer.sled_return, "before the save")
    check(test_save_memory(SAVE) && test_load_memory(SAVE), "the save and the load")
    test_drop_memory_save(SAVE)
    check_action(laborer, Laborer.sled_return, "after the load")
    check_train(laborer, "after the load")

    var last = int2(0)
    let way_back = ticks_until(4000) {
        let returning = in_action(laborer, Laborer.sled_return)
        if (returning) {
            last = figure_get_tile(laborer)
        }
        return !returning
    }
    check(way_back > 0, "the way back ends")
    test_figures_update()
    check_no_sleds("back at the yard")
    check_equal(last, yard_tile, "the end of the way back")
    check(!lives(laborer) || in_action(laborer, Laborer.idle) || in_action(laborer, Laborer.going_out),
        "the laborer is free after the way back")
}

function check_yard_gone() {
    let clay = start_return(true)
    wait_for_return(clay.laborer)
    test_building_destroy_by_enemy(clay.yard)
    test_figures_update()
    test_figures_update()
    check_no_sleds("without the yard")
    check(!in_action(clay.laborer, Laborer.sled_return), "the way back ends without the yard")
}

function check_ferry() {
    var ride = start_ferry_ride()
    set_feature(RETURN, true)
    load_sled(ride.laborer, ride.landing, Resource.clay)
    test_figure_set_action(ride.laborer, int(Laborer.sled_return))
    ride.board()
    ride.sail()
    check_aboard(ride.laborer, true, "on the ferry back")
    ride.land()
    check_action(ride.laborer, Laborer.sled_return, "after the ferry back")
    check_aboard(ride.laborer, false, "after the ferry back")
}

[export]
function run_test() {
    check_no_return()
    check_return()
    check_yard_gone()
    check_ferry()
}
