require tests/integral_test

let MUSIC = "gameopt_sound_music_enabled"
let PLAYLIST = "; mission 5 subset of the vanilla music.txt
advent.mp3 M 5 20 0 499
AMBIENT
sps.mp3 M 5 20 0 499
AMBIENT
sthA.mp3 M 5 20 0 499
watj.mp3 A 5 12 0 100000
Amber.mp3 A 5 12 0 100000
rwD.mp3 M 5 12 500 1499
"

let ADVENT = "city_8"
let SPS = "city_1"
let STHA = "city_2"
let RWD = "city_11"
let WATJ = "city_16"
let AMBER = "city_23"
let AMBIENT = ""
let ORDER = fixed_array(AMBIENT, SPS, AMBIENT, STHA, ADVENT, AMBIENT, SPS, AMBIENT, STHA, ADVENT, AMBIENT, SPS)

function next_track() : string {
    test_music_next_track()
    return test_music_current_track()
}

function is_ambient(track : string) : bool {
    return track == WATJ || track == AMBER
}

function check_tracks_without_playlist() {
    test_music_load_playlist("")
    test_set_campaign_scenario_id(-1)
    test_set_city_population(200)
    music_update()
    var track = test_music_current_track()
    check(!empty(track), "the forced update plays a track")
    for (i in range(10)) {
        let next = next_track()
        check(!empty(next), "the track {i} plays")
        check_not_equal(next, track, "the track {i} is another one")
        track = next
    }
}

function check_tracks_of_playlist() {
    check_equal(test_music_load_playlist(PLAYLIST), 6, "the tracks of the playlist")
    test_set_campaign_scenario_id(5)
    test_set_city_population(200)
    music_stop()
    music_update()
    check_equal(test_music_current_track(), ADVENT, "the first track")
    for (want, i in ORDER, count()) {
        let track = next_track()
        if (want == AMBIENT) {
            check(is_ambient(track), "the track {i} is ambient, got {track}")
        } else {
            check_equal(track, want, "the track {i}")
        }
    }

    test_set_city_population(1000)
    var middle_tracks = 0
    for (i in range(6)) {
        let track = next_track()
        check(track == RWD || is_ambient(track), "the track {i} of the bigger city, got {track}")
        middle_tracks += track == RWD ? 1 : 0
    }
    check(middle_tracks > 0, "the bigger city plays its own track")
}

[export]
function run_test() {
    test_reload_city_session()
    set_feature(MUSIC, true)
    music_stop()
    check_tracks_without_playlist()
    check_tracks_of_playlist()

    set_feature(MUSIC, false)
    check_equal(next_track(), "", "the track without music")
    music_stop()
    test_music_load_playlist("")
    test_set_campaign_scenario_id(-1)
}
