require tests/integral_test

let MUSIC = "gameopt_sound_music_enabled"
let BATTLE = "battle"
let WARSHIPS = 5

function track_with(enemies : int) : string {
    test_set_city_enemies(enemies)
    test_music_frame()
    return test_music_current_track()
}

[export]
function run_test() {
    test_reload_city_session()
    set_feature(MUSIC, true)
    music_stop()
    check_not_equal(track_with(15), BATTLE, "the music of 15 enemies")
    check_equal(track_with(16), BATTLE, "the music of 16 enemies")
    check_log("[sound] music battle AUDIO/Music/Battle.mp3 loop")
    track_with(0)
    check_log("[sound] music fade battle")

    music_stop()
    set_feature(MUSIC, false)
    check_not_equal(track_with(20), BATTLE, "the music of 20 enemies with the music off")
    set_feature(MUSIC, true)
    track_with(0)
    music_stop()

    for (i in range(WARSHIPS)) {
        create_figure(FigureType.enemy_warship, int2(10 + i, 10))
    }
    check_equal(test_count_enemy_warships(), WARSHIPS, "the enemy warships")
    check_equal(track_with(0), BATTLE, "the music of the warships")
    test_reload_city_session()
    music_stop()
}
