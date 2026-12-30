require tests/integral_test

[export]
function run_test() {
    let splash = int(SoundEffect.fire_splash)
    test_sound_emit_effect(splash)
    check_log("[sound] effect {splash} -> Wavs/fire.wav")
    test_sound_emit_track("plague_frogs")
    check_log("[sound] music plague_frogs")
}
