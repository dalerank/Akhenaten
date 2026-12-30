require tests/integral_test

[export]
function run_test() {
    test_run_console_command("show_mission_won")
    check_window_opened("window_mission_won")
}
