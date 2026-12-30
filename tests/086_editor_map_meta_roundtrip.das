require tests/integral_test

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    check(test_editor_map_meta_roundtrip() != 0, "the meta file of the map comes back")
}
