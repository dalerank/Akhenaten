require tests/plague

let TICKS = fixed_array(0, 20, 40, 100, 200, 258, 300, 500)
let FRAMES = fixed_array(0, 4, 5, 6, 7, 1, 0, 0)
let LONG_TIME = 400

function create_corpse(tile : int2) : int {
    let carrier = create_figure(CARRIER, tile)
    test_figure_kill(carrier)
    check(is_corpse(carrier), "the carrier is dead")
    return carrier
}

function lie(corpse, ticks : int) {
    for (_ in range(ticks)) {
        if (is_corpse(corpse)) {
            test_figure_action_perform_dying(corpse)
        }
    }
}

[export]
function run_test() {
    start_plague_city()
    let tile = map_center()
    let corpse = create_corpse(tile)
    lie(corpse, LONG_TIME)
    for (ticks, frame in TICKS, FRAMES) {
        if (ticks != 0) {
            test_figure_set_wait_ticks(corpse, ticks)
        }
        lie(corpse, 3)
        check(is_corpse(corpse), "the corpse lies on its tile")
        check_equal(test_figure_death_frame(corpse), frame, "the frame of the corpse at {ticks} ticks")
        check_equal(figure_get_wait_ticks(corpse), ticks, "the ticks of the corpse")
    }

    set_feature("gameplay_change_plagued_citizen_remake", true)
    let remake = create_corpse(tile + int2(1, 0))
    lie(remake, LONG_TIME)
    check(is_gone(remake), "remake: the corpse is removed")
}
