function retire_fill_ages(lo, hi, per_age) {
    for (var i = 0; i < 100; i++) {
        __test_city_population_set_at_age(i, (i >= lo && i < hi) ? per_age : 0)
    }
}

function retire_workers(retire_at_60) {
    game_features.set('gameplay_change_retire_at_60', retire_at_60)
    city.labor.calculate_workers(1000, 0)
    return city.labor.workers_available
}

function run_test() {
    test_ensure_city_session('data/default.map')
    game_features.set('gameplay_change_fixed_workers', false)

    retire_fill_ages(50, 60, 100)
    var og = retire_workers(false)
    var enhanced = retire_workers(true)
    __log_info_native('[test:retire_at_60] ages 50-59: og=' + og + ' enhanced=' + enhanced)
    if (og == 0 && enhanced == 600) {
        __log_marker('retire_at_60_fifties_work_ok')
    }

    retire_fill_ages(20, 50, 100)
    var og_young = retire_workers(false)
    var enhanced_young = retire_workers(true)
    __log_info_native('[test:retire_at_60] ages 20-49: og=' + og_young + ' enhanced=' + enhanced_young)
    if (og_young == enhanced_young && og_young == 1800) {
        __log_marker('retire_at_60_young_unchanged_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] retire_at_60_fifties_work_ok')
        && __test_find_inlog('[test-marker] retire_at_60_young_unchanged_ok')
}
