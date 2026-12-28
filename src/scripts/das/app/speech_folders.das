module speech_folders

[config_table]
function sound_speech(var speech : sound_speech_t) {
    speech.dirs.set(["Wavs/", "Voice/Mission/", "Voice/Walker/"])
    speech.walker_dir = "Voice/Walker/"
}
