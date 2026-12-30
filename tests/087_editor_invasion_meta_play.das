require tests/integral_test

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    check(test_editor_invasion_meta_play() != 0, "the invasions of the meta file")
}
