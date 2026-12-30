module akh_test_mod

require engine_natives

[on_load]
function akh_test_mod_loaded() {
    log_marker("akh_test_mod loaded")
}
