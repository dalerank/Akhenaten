require tests/integral_test

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    check(test_editor_price_demand_meta_play() != 0, "the prices and demands of the meta file")
}
