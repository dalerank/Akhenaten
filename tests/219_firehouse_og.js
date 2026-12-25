// OG Firehouse / FIGURE_FIREMAN:
//   labor seeker 101, roam 640, detect distance 25,
//   fire_risk -= service_reduction (100) under gameplay_og_fireman;
//   remake default zeros fire_risk in the service radius.
// Markers:
//   [test-marker] firehouse_og_config_ok
//   [test-marker] firehouse_og_risk_subtract_ok
//   [test-marker] firehouse_remake_zero_ok

var __test219_ok = false
var __test219_feat_prev = null

function test219_fail(msg) {
    __log_info_native('[test:219] FAIL: ' + msg)
    if (__test219_feat_prev !== null) {
        game_features.set('gameplay_og_fireman', __test219_feat_prev)
    }
    __test_signal_ready()
}

function run_test() {
    __log_info_native('[test:219] firehouse OG behavior')
    test_ensure_city_session('data/default.map')

    __test219_feat_prev = game_features.get('gameplay_og_fireman')

    var cfg = city.get_building_params_by_type(BUILDING_FIREHOUSE)
    if ((cfg.min_houses_coverage | 0) !== 101) {
        return test219_fail('min_houses_coverage want 101 got ' + cfg.min_houses_coverage)
    }
    if ((cfg.building_size | 0) !== 1) {
        return test219_fail('building_size want 1 got ' + cfg.building_size)
    }
    var laborers = __test_building_dcy(BUILDING_FIREHOUSE, 'laborers', 0)
    if (laborers !== 6) {
        return test219_fail('laborers want 6 got ' + laborers)
    }
    if ((__test_figure_type_max_roam(FIGURE_FIREMAN) | 0) !== 640) {
        return test219_fail('fireman max_roam want 640')
    }
    var detection = __figure_get_static_params_property(FIGURE_FIREMAN, 'fire_detection_distance')
    if (detection !== 25) {
        return test219_fail('fire_detection_distance want 25 got ' + detection)
    }
    __log_marker('firehouse_og_config_ok')

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0

    // --- OG: absolute subtract, not zero ---
    game_features.set('gameplay_og_fireman', true)
    var hut = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, cx, cy)
    if (!hut) {
        return test219_fail('create hut failed')
    }
    var hut_b = city.get_building(hut)
    hut_b.fire_risk = 250
    var fireman = test_figure_create(FIGURE_FIREMAN, cx, cy)
    if (!fireman) {
        return test219_fail('create fireman for OG risk failed')
    }
    __test_figure_provide_service(fireman)
    var after = hut_b.fire_risk | 0
    var amount = __figure_get_static_params_property(FIGURE_FIREMAN, 'risk_reduction_amount')
    var expect = 250 - amount
    if (expect < 0) {
        expect = 0
    }
    if (after !== expect) {
        return test219_fail('OG fire_risk want ' + expect + ' got ' + after + ' (amount=' + amount + ')')
    }
    __log_marker('firehouse_og_risk_subtract_ok')

    // --- Remake default: full clear ---
    game_features.set('gameplay_og_fireman', false)
    hut_b.fire_risk = 250
    var remake_fireman = test_figure_create(FIGURE_FIREMAN, cx, cy)
    if (!remake_fireman) {
        return test219_fail('create remake fireman failed')
    }
    __test_figure_provide_service(remake_fireman)
    if ((hut_b.fire_risk | 0) !== 0) {
        return test219_fail('remake fire_risk want 0 got ' + hut_b.fire_risk)
    }
    __log_marker('firehouse_remake_zero_ok')

    game_features.set('gameplay_og_fireman', __test219_feat_prev)
    __test219_ok = true
    __test_signal_ready()
}

function check_valid() {
    var markers = [
        'firehouse_og_config_ok',
        'firehouse_og_risk_subtract_ok',
        'firehouse_remake_zero_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + markers[i])) {
            __log_info_native('[test:219] missing marker: ' + markers[i])
            return false
        }
    }
    return __test219_ok
}
