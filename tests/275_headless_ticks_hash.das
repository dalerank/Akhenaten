require tests/state_hash

let TICKS = 500

struct CityRun {
    before : string
    after : string
}

function run_city() : CityRun {
    test_crt_srand(1)
    test_reload_city_session()
    test_process_events()
    let before = test_state_hash()
    check_equal(test_run_ticks(TICKS), TICKS, "the ticks of the run")
    return CityRun(before = before, after = test_state_hash())
}

[export]
function run_test() {
    let first = run_city()
    let second = run_city()
    check_same_state(first.before, second.before, "the second start")
    check_same_state(first.after, second.after, "the second run")
}
