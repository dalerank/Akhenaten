require tests/integral_test

[export]
function run_test() {
    test_run_console_command("show_victory_dialog")
    check_window_opened("window_victory_dialog")
}
