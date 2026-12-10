// Sound effects and music tracks sent from the simulation as events reach the sound manager.

var __t494_ok = false

function t494_fail(msg) {
    __log_info_native('[test:494] FAIL: ' + msg)
    __test_signal_ready()
}

function run_test() {
    __log_info_native('[test:494] sound events reach the sound manager')

    __test_sound_emit_effect(SOUND_EFFECT_FIRE_SPLASH)
    var effect_line = '[sound] effect ' + SOUND_EFFECT_FIRE_SPLASH + ' -> Wavs/fire.wav'
    if (!__test_find_inlog(effect_line)) {
        return t494_fail('effect event not played, missing: ' + effect_line)
    }

    __test_sound_emit_track('plague_frogs')
    if (!__test_find_inlog('[sound] music plague_frogs')) {
        return t494_fail('track event not played, missing: [sound] music plague_frogs')
    }

    __log_marker('sound_events_reach_the_mixer_ok')
    __t494_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __t494_ok && __test_find_inlog('[test-marker] sound_events_reach_the_mixer_ok')
}
