require tests/integral_test

[export]
function run_test() {
    test_ensure_city_session()
    test_pump_frames(5)
    let had_page = test_find_inlog("residency_atlas: page allocated")
    test_render_device_reset()
    test_pump_frames(5)
    check(!had_page || test_find_inlog("residency_atlas: atlas invalidated"), "the atlas does not keep its page")
    test_run_console_command("render_stats t419")
    check_log("render_stats[t419]")
}
