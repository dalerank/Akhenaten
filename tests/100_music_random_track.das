require tests/integral_test

let MUSIC = "gameopt_sound_music_enabled"
let SMALL_CITY = 200
let BIG_CITY = 5000
let CHOICES = 30
let REGULAR_UPDATES = 12

function regular_updates() {
    for (_ in range(REGULAR_UPDATES)) {
        test_music_update(false)
    }
}

[export]
function run_test() {
    test_reload_city_session()
    set_feature(MUSIC, true)
    music_stop()
    test_set_city_population(SMALL_CITY)

    var tracks : table<string>
    for (i in range(CHOICES)) {
        let before = test_music_current_track()
        music_update()
        let track = test_music_current_track()
        check(!empty(track), "the choice {i} plays a track")
        check_not_equal(track, before, "the track of the choice {i} is another one")
        tracks.insert(track)
    }
    check(length(tracks) >= 2, "{CHOICES} choices give different tracks")

    let track = test_music_current_track()
    regular_updates()
    check_equal(test_music_current_track(), track, "the track after the regular updates")

    test_set_city_population(BIG_CITY)
    regular_updates()
    check_not_equal(test_music_current_track(), track, "the track of the big city")
    music_stop()
}
