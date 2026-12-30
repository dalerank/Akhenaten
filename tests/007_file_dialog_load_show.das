require tests/integral_test

[export]
function run_test() {
    test_ensure_city_session()
    window_show_by_id("file_dialog_load")
    check_window_opened("file_dialog_load")
}
