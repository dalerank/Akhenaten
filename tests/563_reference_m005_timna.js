function run_test() {
    test_features_default()
    __reference_playthrough_start(5)
    while (__reference_playthrough_running()) {
        __test_run_ticks(50)
    }
    __test_signal_ready()
}

function check_valid() {
    return __reference_playthrough_won_month() > 0
}
