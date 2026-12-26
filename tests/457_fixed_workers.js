// WR1 / WR4: fixed worker ratio — % of plebs via gameplay_fixed_worker_percent.
// Markers:
//   [test-marker] fixed_workers_calc_ok
//   [test-marker] fixed_workers_on_pool_ok
//   [test-marker] fixed_workers_advisor_pct_ok
//   [test-marker] fixed_workers_percent_feature_ok
//   [test-marker] fixed_workers_advisor_not_38_ok
//   [test-marker] fixed_workers_age_skew_ok

function fixed_workers_snapshot_ages() {
    var snap = []
    for (var i = 0; i < 100; i++) {
        snap.push(city.population_stats.at_age(i))
    }
    return snap
}

function fixed_workers_restore_ages(snap) {
    for (var i = 0; i < 100; i++) {
        __test_city_population_set_at_age(i, snap[i])
    }
}

function fixed_workers_clear_ages() {
    for (var i = 0; i < 100; i++) {
        __test_city_population_set_at_age(i, 0)
    }
}

function fixed_workers_fill_ages(lo, hi, per_age) {
    for (var i = lo; i < hi; i++) {
        __test_city_population_set_at_age(i, per_age)
    }
}

// The second line of the census page: "<label> <percent>".
function fixed_workers_advisor_pct() {
    city.set_advisor_available(ADVISOR_POPULATION, 1)
    emit event_show_advisor{ advisor: ADVISOR_POPULATION }
    __test_pump_frames(3)
    for (var i = 0; i < 3 && __test_window_ui_text('advisor_population_window', 'title') != __loc(55, 1); i++) {
        emit advisor_population_window.next_graph{ value: 0 }
        __test_pump_frames(2)
    }
    var line = __test_window_list_draw_text('advisor_population_window', 'info_lines_list', 1)
    ui.window_city_show()
    __test_pump_frames(2)
    var label = __loc('#TR_ADVISOR_PERCENT_IN_WORKFORCE') + ' '
    return line.indexOf(label) == 0 ? parseInt(line.substring(label.length)) : -1
}

function run_test() {
    __log_info_native('[test:457] fixed workers ratio')
    test_ensure_city_session('data/default.map')

    var ages_snap = fixed_workers_snapshot_ages()
    var flags_fixed = game_features.get('gameplay_change_fixed_workers')
    var flags_pct = game_features.get('gameplay_fixed_worker_percent')

    function done() {
        fixed_workers_restore_ages(ages_snap)
        game_features.set('gameplay_fixed_worker_percent', flags_pct)
        game_features.set('gameplay_change_fixed_workers', flags_fixed)
        __test_signal_ready()
    }

    game_features.set('gameplay_change_fixed_workers', true)
    game_features.set('gameplay_fixed_worker_percent', 38)

    var calc = city.labor.calc_fixed_workers_available(1000)
    if (calc != 380) {
        __log_info_native('[test:457] calc want 380 got ' + calc)
        done()
        return
    }
    __log_marker('fixed_workers_calc_ok')

    city.labor.calculate_workers(1000, 250)
    var avail = city.labor.workers_available
    if (avail != 380) {
        __log_info_native('[test:457] pool want 380 got ' + avail)
        done()
        return
    }
    __log_marker('fixed_workers_on_pool_ok')

    // Advisor must use workers_available / total — never hardcode 38.
    var cur = city.population_stats.current
    if (!cur) {
        var pct_empty = fixed_workers_advisor_pct()
        if (pct_empty != 0) {
            __log_info_native('[test:457] advisor empty want 0 got ' + pct_empty)
            done()
            return
        }
        __log_marker('fixed_workers_advisor_pct_ok')
        // Empty city → 0% of total (already ≠ feature percent 38).
        __log_marker('fixed_workers_advisor_not_38_ok')
    } else {
        var pct = fixed_workers_advisor_pct()
        var expect = (100 * avail / cur) | 0
        if (pct != expect) {
            __log_info_native('[test:457] advisor want ' + expect + ' got ' + pct
                + ' (avail=' + avail + ' cur=' + cur + ')')
            done()
            return
        }
        __log_marker('fixed_workers_advisor_pct_ok')
        // Mixed plebs/patricians: % of total must not falsely read as feature percent.
        if (pct == 38) {
            __log_info_native('[test:457] advisor pct unexpectedly 38 of total'
                + ' (avail=' + avail + ' cur=' + cur + ')')
            done()
            return
        }
        __log_marker('fixed_workers_advisor_not_38_ok')
    }

    game_features.set('gameplay_fixed_worker_percent', 40)
    calc = city.labor.calc_fixed_workers_available(1000)
    city.labor.calculate_workers(1000, 0)
    if (calc != 400 || city.labor.workers_available != 400) {
        __log_info_native('[test:457] percent feature want 400 got calc='
            + calc + ' avail=' + city.labor.workers_available)
        done()
        return
    }
    __log_marker('fixed_workers_percent_feature_ok')

    // Age skew: fixed ON stable; OFF differs young vs working-age census.
    game_features.set('gameplay_fixed_worker_percent', 38)
    game_features.set('gameplay_change_fixed_workers', true)
    fixed_workers_clear_ages()
    fixed_workers_fill_ages(0, 20, 50) // children only
    city.labor.calculate_workers(1000, 0)
    var fixed_young = city.labor.workers_available

    fixed_workers_clear_ages()
    fixed_workers_fill_ages(20, 50, 50) // working ages 20–49
    city.labor.calculate_workers(1000, 0)
    var fixed_working = city.labor.workers_available
    if (fixed_young != 380 || fixed_working != 380) {
        __log_info_native('[test:457] fixed age-invariant want 380 got young='
            + fixed_young + ' working=' + fixed_working)
        done()
        return
    }

    game_features.set('gameplay_change_fixed_workers', false)
    fixed_workers_clear_ages()
    fixed_workers_fill_ages(0, 20, 50)
    city.labor.calculate_workers(1000, 0)
    var off_young = city.labor.workers_available

    fixed_workers_clear_ages()
    fixed_workers_fill_ages(20, 50, 50)
    city.labor.calculate_workers(1000, 0)
    var off_working = city.labor.workers_available
    if (off_young == off_working) {
        __log_info_native('[test:457] OFF age-skew expected differ young='
            + off_young + ' working=' + off_working)
        done()
        return
    }
    __log_marker('fixed_workers_age_skew_ok')

    done()
}

function check_valid() {
    var markers = [
        'fixed_workers_calc_ok',
        'fixed_workers_on_pool_ok',
        'fixed_workers_advisor_pct_ok',
        'fixed_workers_advisor_not_38_ok',
        'fixed_workers_percent_feature_ok',
        'fixed_workers_age_skew_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        var marker = '[test-marker] ' + markers[i]
        if (!__test_find_inlog(marker)) {
            __log_info_native('[test:457] missing marker: ' + marker)
            return false
        }
    }
    return true
}

run_test()
