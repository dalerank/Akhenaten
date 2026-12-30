require tests/integral_test

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    check(test_editor_request_roundtrip() != 0, "the requests come back from the events")
}
