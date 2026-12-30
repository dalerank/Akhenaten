require tests/integral_test

let LAST_DAY = 1

function check_burns(ruin : int) {
    check_equal(test_building_is_rubble(ruin), 0, "the ruin {ruin} is rubble before the fireman comes")
    let days = test_building_fire_duration(ruin)
    check(days > LAST_DAY, "the days of the fire in the ruin {ruin}, {days}")
}

function check_extinguished(ruin : int) {
    test_random_set_state(int(0x1234567), int(0x7654321))
    let random = test_random_iv1()
    for (tick in range(3)) {
        check_equal(test_fireman_extinguish_tick(ruin), LAST_DAY, "the days of the fire after tick {tick} of a fireman")
    }
    check_equal(test_random_iv1(), random, "the random state")
    check_equal(test_building_is_rubble(ruin), 0, "the ruin {ruin} is rubble before its next update")
    burning_ruin_update(ruin)
    check_equal(test_building_is_rubble(ruin), 1, "the ruin {ruin} is rubble after its next update")
    check(test_building_fire_duration(ruin) <= 0, "the fire in the rubble {ruin}")
}

[export]
function run_test() {
    test_reload_city_session()
    for (i in range(4)) {
        let tile = map_center() + int2(-6 + i * 4, 10)
        let ruin = test_burning_ruin_create(tile.x, tile.y)
        check(ruin != 0, "a burning ruin at {tile}")
        for (_ in range(i * 5)) {
            burning_ruin_update(ruin)
        }
        check_burns(ruin)
        check_extinguished(ruin)
    }
}
