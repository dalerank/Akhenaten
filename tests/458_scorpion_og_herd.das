require tests/animals

// FIGURE_SCORPION herd: OG create_herd_animals (animals_wild.c) and update_predators (herds.c) with the scorpion climate
// record (max_figures 2, spawn_delay 20, move_delay 20, roam_radius 7, spawns into an empty herd).

[export]
function run_test() {
    test_reload_city_session()
    check_predator_herd(FigureType.scorpion, HerdRules(size = 2, spawn_delay = 20, move_delay = 20, reach = 5,
        emptied_updates = 21, emptied_size = 1))
}
