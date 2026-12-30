module reference shared public

require tests/integral_test public

function play_reference(mission : int) {
    test_features_default()
    check(reference_playthrough_start(mission), "the playthrough of the mission {mission} starts")
    while (reference_playthrough_running()) {
        test_run_ticks(50)
    }
    check(reference_playthrough_won_month() > 0, "the mission {mission} is won")
}
