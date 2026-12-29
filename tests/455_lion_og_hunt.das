require tests/animals

// FIGURE_LION hunt and bite: OG predator_find_prey_nearby with the lion climate record (hunt_delay 18,
// hunt_radius 14 rings, chase wait radius * 18), no hunger, and melee at OG attack 10.

[export]
function run_test() {
    test_reload_city_session()
    check_predator_hunt(FigureType.lion, HuntRules(delay = 18, radius = 14, attack = 10))
}
