require tests/animals

// FIGURE_SCORPION hunt and bite: OG predator_find_prey_nearby with the scorpion climate record (hunt_delay 20,
// hunt_radius 6 rings, chase wait radius * 18), no hunger, and melee at OG attack 4.

[export]
function run_test() {
    test_reload_city_session()
    check_predator_hunt(FigureType.scorpion, HuntRules(delay = 20, radius = 6, attack = 4))
}
