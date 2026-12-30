module akh_test_broken_mod

[on_load]
function akh_test_broken_mod_loaded() {
    akh_test_missing_function()
}
