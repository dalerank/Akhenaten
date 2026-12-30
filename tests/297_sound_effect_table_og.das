require tests/integral_test

let EFFECTS = "gameopt_sound_effects_enabled"
let SILENT = -1

function check_effect(effect : SoundEffect; wav : string) {
    let channel = test_sound_play_effect(int(effect))
    check(channel >= 2 && channel <= 44, "{effect} plays on an effects channel, got {channel}")
    check_log("[sound] effect {int(effect)} -> Wavs/{wav} channel {channel}")
}

function check_silent(effect : SoundEffect) {
    check_equal(test_sound_play_effect(int(effect)), SILENT, "the channel of {effect}")
    check_log("[sound] effect {int(effect)} -> silent")
}

[export]
function run_test() {
    test_reload_city_session()
    set_feature(EFFECTS, true)
    check_effect(SoundEffect.explosion, "crash.wav")
    check_effect(SoundEffect.fanfare, "fanfare1.wav")
    check_effect(SoundEffect.fanfare_urgent, "fanfare1.wav")
    check_effect(SoundEffect.icon, "button.wav")
    check_effect(SoundEffect.sidebar, "menu.wav")
    check_effect(SoundEffect.fire_splash, "fire.wav")
    check_effect(SoundEffect.ship_collision_beam, "ship_collision_beam.wav")
    check_silent(SoundEffect.flooded)
    check_silent(SoundEffect.marching)

    set_feature(EFFECTS, false)
    check_equal(test_sound_play_effect(int(SoundEffect.explosion)), SILENT, "the channel with the effects off")
}
