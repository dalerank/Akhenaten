require tests/animals

// FIGURE_ASP idle cycle: OG figure_asp_action SPAWNED / CHOOSE / IDLE / REST (asp_walk_near) / WALK.

[export]
function run_test() {
    test_reload_city_session()
    let asp = create_lone_animal(FigureType.asp)
    check_idle_cycle(asp, RestRules(base = 50))
}
