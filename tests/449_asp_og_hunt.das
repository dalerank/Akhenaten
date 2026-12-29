require tests/animals

// FIGURE_ASP hunt and bite: OG predator_find_prey_nearby (hunt_delay 30, hunt_radius 6 rings,
// chase wait radius * 18) and figure_combat_attack_figure_at (predator category bites citizens).

[export]
function run_test() {
    test_reload_city_session()
    check_predator_hunt(FigureType.asp, HuntRules(delay = 30, radius = 6, attack = 5))
}
