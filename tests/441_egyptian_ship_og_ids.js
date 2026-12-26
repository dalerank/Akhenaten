// OG figure_type.h: FIGURE_ENEMY_EGYPTIAN_WARSHIP = 100, FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP = 101 (51 is the
// barbarian archer). A sea invasion of Egypt launches its ships with exactly those type ids.
// Markers:
//   [test-marker] egyptian_ship_ids_ok
//   [test-marker] egyptian_sea_invasion_types_ok

var __test441_ok = false

function test441_fail(msg) {
    __log_info_native('[test:441] FAIL: ' + msg)
    __test_signal_ready()
}

function test441_count(type) {
    var n = 0
    for (var i = 1; i < 2000; i++) {
        if (__figure_get_type(i) == type && __test_figure_is_alive(i)) {
            n++
        }
    }
    return n
}

function run_test() {
    __log_info_native('[test:441] egyptian ship figure ids match OG')

    if (FIGURE_ENEMY_EGYPTIAN_WARSHIP !== 100 || FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP !== 101) {
        return test441_fail('warship=' + FIGURE_ENEMY_EGYPTIAN_WARSHIP + ' transport=' + FIGURE_ENEMY_EGYPTIAN_TRANSPORT_SHIP)
    }
    __log_marker('egyptian_ship_ids_ok')

    for (var nation = ENEMY_0_HYKSOS; nation <= ENEMY_14_BARBARIAN; nation++) {
        if (nation == ENEMY_13_BEDOUIN) {
            continue
        }
        var warship = __test_enemy_army_value(nation, 'warship')
        var transport = __test_enemy_army_value(nation, 'transport')
        if (warship <= 0 || transport <= 0) {
            return test441_fail('enemy army ' + nation + ' warship=' + warship + ' transport=' + transport)
        }
        if (nation == ENEMY_12_EGYPTIAN && (warship != 100 || transport != 101)) {
            return test441_fail('egyptian army ships ' + warship + '/' + transport)
        }
    }

    test_reload_city_session('data/default.map')
    __test_clear_enemy_formations()
    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    __test_make_lake(cx - 10, cy, 20, 8)
    __test_invasion_points_clear()
    __test_invasion_sea_point_set(0, cx + 4, cy + 4)
    __test_disembark_point_add(cx - 8, cy - 1)

    var started = city.start_foreign_army_invasion({
        mode: ATTACK_TYPE_ENEMIES,
        enemy: ENEMY_12_EGYPTIAN,
        size: 32,
        invasion_id: 23,
        via_sea: 1,
        sea_point: 0,
        warships: 2
    })
    if (!started) {
        return test441_fail('egyptian sea invasion did not start')
    }
    var warships = test441_count(100)
    var transports = test441_count(101)
    if (warships != 2 || transports != 2 || test441_count(51) != 0 || test441_count(141) != 0) {
        return test441_fail('type 100=' + warships + ' type 101=' + transports + ' type 51=' + test441_count(51)
            + ' type 141=' + test441_count(141))
    }
    __log_marker('egyptian_sea_invasion_types_ok')

    __test441_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test441_ok
        && __test_find_inlog('[test-marker] egyptian_ship_ids_ok')
        && __test_find_inlog('[test-marker] egyptian_sea_invasion_types_ok')
}
