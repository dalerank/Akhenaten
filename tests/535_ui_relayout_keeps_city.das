require tests/display

let LAID_OUT = "script reloaded :ui_"

[export]
function run_test() {
    test_reload_city_session()
    test_pump_frames(5)
    let start = window_size()
    apply_window_size(start + int2(200, 100))
    test_pump_frames(10)
    apply_window_size(start)
    test_pump_frames(10)

    for (_ in range(20)) {
        if (!test_find_inlog(LAID_OUT)) {
            test_sleep_ms(50)
            test_pump_frames(2)
        }
    }
    check_log(LAID_OUT)
    check_log("refresh=windows")
}
