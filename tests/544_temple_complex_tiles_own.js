// A temple complex placed through the planner owns its whole 7x13 site in every view orientation: the main
// building, the altar, the oracle and every decorative tile (floor, statues) belong to the complex.
// Markers:
//   [test-marker] t544_ok
//   [test-marker] t544_fail:<what>
//   [test:544] view <n> owned <count> digest <crc>

var __t544_failed = false

function t544_fail(what) {
    __log_info_native('[test-marker] t544_fail:' + what)
    __t544_failed = true
}

function t544_owned(bid, cx, cy) {
    var owned = 0
    for (var y = cy - 16; y <= cy + 16; y++) {
        for (var x = cx - 16; x <= cx + 16; x++) {
            var b = __building_at(x, y)
            if (b && __building_main_id(b) == bid) {
                owned++
            }
        }
    }
    return owned
}

function t544_run() {
    for (var view = 0; view < 4; view++) {
        if (!test_reload_city_session('data/default.map')) {
            return t544_fail('load')
        }
        __test_set_treasury(50000)
        __camera_rotate_north()
        for (var r = 0; r < view; r++) {
            __camera_rotate_right()
        }
        var tile = test_find_buildable_tile(BUILDING_TEMPLE_COMPLEX_OSIRIS)
        if (!tile) {
            return t544_fail('no_tile:' + view)
        }
        var bid = test_building_place(BUILDING_TEMPLE_COMPLEX_OSIRIS, tile.x, tile.y)
        if (!bid) {
            return t544_fail('place:' + view)
        }
        var owned = t544_owned(bid, tile.x, tile.y)
        __log_info_native('[test:544] view ' + view + ' owned ' + owned + ' digest ' + __test_state_digest())
        if (owned != 91) {
            t544_fail('owned:' + view + ':' + owned)
        }
    }
    __camera_rotate_north()
}

function run_test() {
    t544_run()
    if (!__t544_failed) {
        __log_info_native('[test-marker] t544_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return !__t544_failed && __test_find_inlog('[test-marker] t544_ok')
}
