require tests/animals

// FIGURE_LION herd: OG create_herd_animals (animals_wild.c) and update_predators (herds.c) with the lion climate record
// (max_figures 4, spawn_only_when_present, spawn_delay 12, move_delay 18, roam_radius 10).

[export]
function run_test() {
    test_reload_city_session()
    check_predator_herd(FigureType.lion, HerdRules(size = 4, spawn_delay = 12, move_delay = 18, reach = 9,
        emptied_updates = 40, emptied_size = 0))
}
