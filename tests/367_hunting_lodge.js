// Hunting lodge: place on data/default.map, a staffed lodge sends max_hunters hunters (#421).
//
// Markers:
//   [test-marker] test_building_placed:type_<BUILDING_HUNTING_LODGE>:...
//   [test-marker] hunting_lodge_party_ok

var __test367_bid = null
var __test367_ok = false

function test367_expect(cond, msg) {
    if (!cond) {
        __log_info_native('[test:367] FAIL: ' + msg)
        return false
    }
    return true
}

function run_test() {
    __log_info_native('[test:367] hunting lodge placement')
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)

    var bid = test_building_place(BUILDING_HUNTING_LODGE, -1, -1)
    __test367_bid = bid
    if (!bid) {
        __log_info_native('[test:367] FAIL: test_building_place failed')
        __test_signal_ready()
        return
    }

    __test_building_set_workers(bid, 6)
    __test_building_force_road_access(bid)
    for (var i = 0; i < 5; i++) {
        __test_hunting_lodge_spawn_figure(bid)
    }
    var hunters = __test_count_figures(FIGURE_OSTRICH_HUNTER) + __test_count_figures(FIGURE_ANTELOPE_HUNTER)
        + __test_count_figures(FIGURE_BIRDS_HUNTER)
    if (!test367_expect(hunters == 3, 'fully staffed lodge should send 3 hunters in 5 days, got ' + hunters)) {
        __test_signal_ready()
        return
    }
    __log_marker('hunting_lodge_party_ok')

    __test367_ok = true
    __test_signal_ready()
}

function check_valid() {
    if (!__test367_ok) {
        __log_info_native('[test:367] run_test did not complete')
        return false
    }

    if (!test_assert_building_placed(__test367_bid, BUILDING_HUNTING_LODGE, 'test:48')) {
        return false
    }

    var markers = [
        '[test-marker] hunting_lodge_party_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog(markers[i])) {
            __log_info_native('[test:367] missing marker: ' + markers[i])
            return false
        }
    }
    return true
}
