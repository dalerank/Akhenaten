require tests/state_hash

let DEFAULT_MAP_FILE = "data/default.map"
let NUBT_MAP_FILE = "data/maps/m_000_nubt.map"
let DAYS = 20
let DAYS_BEFORE = 40
let TICKS_PER_DAY = 50

struct State {
    digest : string
    chunks : string
}

struct MapRun {
    loaded : State
    ran : State
}

function load_with_seed(path : string; seed : int) {
    test_crt_srand(seed)
    test_libc_srand(seed)
    test_reload_city_session(path)
    test_process_events()
}

function run_days(days : int) {
    check_equal(test_run_ticks(days * TICKS_PER_DAY), days * TICKS_PER_DAY, "the ticks of {days} days")
}

function state() : State {
    return State(digest = test_state_digest(), chunks = test_state_hash())
}

function run_map(path : string) : MapRun {
    load_with_seed(path, 1)
    var run : MapRun
    run.loaded = state()
    run_days(DAYS)
    run.ran = state()
    return run
}

function check_state(clean, now : State; what : string) {
    check(!empty(clean.digest), "the state is read")
    check_equal(now.digest, clean.digest, "the state of {what}, the chunks {changed_chunks(clean.chunks, now.chunks)}")
}

function check_map_after(path, other : string) {
    let clean = run_map(path)
    load_with_seed(other, 7)
    test_barracks_request_tower_sentry()
    run_days(DAYS_BEFORE)
    let after = run_map(path)
    check_state(clean.loaded, after.loaded, "{path} loaded after {other}")
    check_state(clean.ran, after.ran, "{path} that ran after {other}")
}

[export]
function run_test() {
    check_map_after(NUBT_MAP_FILE, DEFAULT_MAP_FILE)
    check_map_after(DEFAULT_MAP_FILE, NUBT_MAP_FILE)
}
