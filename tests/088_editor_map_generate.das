require tests/integral_test

let SEED = 173
let SEEDS = 64

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    let map = test_editor_map_generate(SEED)
    check(map != 0, "a map of the seed {SEED}")
    check_equal(test_editor_map_generate(SEED), map, "the map of the same seed")
    check_equal(test_editor_map_generate_invalid_count(1, SEEDS), 0, "the maps of {SEEDS} seeds nobody can play")
}
