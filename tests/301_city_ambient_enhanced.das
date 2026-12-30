require tests/state_hash
require daslib/strings_boost

let AMBIENT = "gameplay_enhanced_city_ambient"
let TICKS = 200
let MAX_VOICES = 4

struct CityRun {
    voices : string
    channel : int
    state : string
}

function run_city(enhanced : bool) : CityRun {
    test_crt_srand(1)
    test_reload_city_session()
    set_feature(AMBIENT, enhanced)
    test_set_treasury(100000)
    let granary = test_building_place(BuildingType.granary)
    check(granary != 0, "the granary is placed")
    let channel = test_sound_city_mark_building(granary, 0)
    test_camera_center_building(granary)
    test_pump_frames(6)
    let voices = test_sound_ambient_summary()
    test_run_ticks(TICKS)
    test_pump_frames(6)
    test_process_events()
    return CityRun(voices = voices, channel = channel, state = test_state_hash())
}

function check_voices(run : CityRun) {
    let voices <- split(run.voices, " ")
    check(length(voices) <= MAX_VOICES, "at most {MAX_VOICES} voices, got {run.voices}")
    let loudest <- split(voices[0], ":")
    if (check_equal(length(loudest), 3, "the parts of the loudest voice '{voices[0]}'")) {
        check_equal(to_int(loudest[0]), run.channel, "the channel of the loudest voice")
        let pan = to_int(loudest[2])
        check(pan >= 30 && pan <= 70, "the granary is near the middle, got {pan}%")
    }
    check_log("[sound] ambient voices {run.channel}:")
}

function check_same_simulation(off, on : string) {
    let changed = changed_chunks(off, on)
    if (changed != "") {
        let changed_anyway <- split(changed_chunks(off, run_city(false).state), " ")
        for (chunk in split(changed, " ")) {
            check(has_value(changed_anyway, chunk), "the chunk {chunk} differs only with the sound")
        }
    }
}

[export]
function run_test() {
    let off = run_city(false)
    check_equal(off.voices, "", "the voices with the feature off")
    let on = run_city(true)
    set_feature(AMBIENT, false)
    test_pump_frames(1)
    check_voices(on)
    check_same_simulation(off.state, on.state)
}
