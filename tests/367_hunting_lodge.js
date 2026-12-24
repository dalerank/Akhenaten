// Hunting lodge: place on data/default.map and verify config for the
// game-meat hunting fix (#421) — max_hunters, hunter attack range/damage/delay.
//
// Markers:
//   [test-marker] test_building_placed:type_<BUILDING_HUNTING_LODGE>:...
//   [test-marker] hunting_lodge_party_ok
//   [test-marker] ostrich_hunter_config_ok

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
    __log_info_native('[test:367] hunting lodge placement + config')
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)

    // --- hunter combat config (figures.js) ---
    var hunter = figure_ostrich_hunter
    if (!hunter) {
        __log_info_native('[test:367] FAIL: figure_ostrich_hunter config missing')
        __test_signal_ready()
        return
    }
    if (!test367_expect(hunter.attack_distance == 3,
            'attack_distance want 3, got ' + hunter.attack_distance)
        || !test367_expect(hunter.animal_attack_value == 100,
            'animal_attack_value want 100, got ' + hunter.animal_attack_value)
        || !test367_expect(hunter.shoot_tick == 9,
            'shoot_tick want 9, got ' + hunter.shoot_tick)
        || !test367_expect(hunter.shoot_timeout == 300,
            'shoot_timeout want 300, got ' + hunter.shoot_timeout)) {
        __test_signal_ready()
        return
    }
    __log_marker('ostrich_hunter_config_ok')

    // --- placement ---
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
        '[test-marker] hunting_lodge_party_ok',
        '[test-marker] ostrich_hunter_config_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog(markers[i])) {
            __log_info_native('[test:367] missing marker: ' + markers[i])
            return false
        }
    }
    return true
}
