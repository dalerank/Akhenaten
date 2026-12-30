require tests/integral_test

[export]
function run_test() {
    window_show_by_id("window_hotkey_config")
    check_window_opened("window_hotkey_config")
}
