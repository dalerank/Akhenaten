require tests/integral_test

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    check(test_editor_win_criteria_meta() != 0, "the goals of the meta file")
}
