require tests/integral_test
require tests/random_streams

let NAME_COUNTERS = 41
let SPOT_FRAMES = 24
let SPOT_RANDOM_PAUSE = 100
let SPOT_PAUSE = 25
let SPOT_TICKS = 400

function check_stream(state : int; what : string) : bool {
    return check_equal(test_crt_sync_state31(), crt_next(state), "the random numbers of {what}")
}

function check_new_figures() {
    for (i in range(20)) {
        let state = test_crt_sync_state31()
        create_figure(FigureType.tax_collector)
        check_stream(crt_next(state), "the new figure {i}")
    }
}

function check_name_counters() {
    var state = test_crt_sync_state31()
    test_figure_name_init()
    for (i in range(NAME_COUNTERS)) {
        let counter = NAME_COUNTERS - 1 - i
        state = crt_next(state)
        check_equal(test_figure_name_counter(counter), crt_number(state) & 15, "the counter of names {counter}")
    }
    check_stream(state, "the counters of names")
}

function check_fishing_spot() {
    var state = test_crt_sync_state31()
    let spot = test_fishing_spot_create(10, 10)
    check(spot != 0, "a fishing spot")
    state = crt_advance(state, 2)
    var frame = crt_number(state) & 31
    var wait = 0
    var pause = 0
    var cycles = 0
    check_equal(test_fishing_spot_state(spot), frame, "the first frame of the spot")
    check_stream(state, "a new fishing spot")
    state = crt_next(state)

    for (tick in range(SPOT_TICKS)) {
        if (frame < SPOT_FRAMES) {
            frame++
            state = crt_next(state)
            wait = crt_number(state) % SPOT_RANDOM_PAUSE
        } else {
            frame = SPOT_FRAMES
            pause++
            if (pause >= wait + SPOT_PAUSE) {
                pause = 0
                frame = 0
                cycles++
            }
        }
        test_fishing_spot_og_tick(spot)
        check_equal(test_fishing_spot_state(spot), frame | wait << 8 | pause << 16, "the spot after the tick {tick}")
    }
    check_stream(state, "the ticks of the spot")
    check(cycles > 0, "the spot ends a pause in {SPOT_TICKS} ticks")
}

function check_no_reseed_from_clock() {
    let state = test_crt_sync_state31()
    test_crt_reseed_from_clock(12345)
    check_stream(state, "the reseed from the clock")
}

[export]
function run_test() {
    test_reload_city_session()
    check_new_figures()
    check_name_counters()
    check_fishing_spot()
    check_no_reseed_from_clock()
}
