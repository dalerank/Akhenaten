require tests/integral_test

function check_stays(ruin, distance, ticks : int) {
    check_equal(test_fireman_ticks_at_fire(ruin, distance), ticks, "the ticks of a fireman {distance} tiles from the ruin")
}

[export]
function run_test() {
    test_reload_city_session()
    let tile = map_center() + int2(0, 10)
    let ruin = test_burning_ruin_create(tile.x, tile.y)
    check(ruin != 0, "a burning ruin")
    check_stays(ruin, 1, 50)
    check_stays(ruin, 3, 37)
}
