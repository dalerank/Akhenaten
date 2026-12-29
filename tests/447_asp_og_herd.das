require tests/animals

// FIGURE_ASP herd: OG create_herd_animals (animals_wild.c) and update_predators (herds.c).

[export]
function run_test() {
    test_reload_city_session()
    check_predator_herd(FigureType.asp, HerdRules(size = 6, spawn_delay = 16, move_delay = 30, reach = 2,
        emptied_updates = 17, emptied_size = 1))
}
