require tests/animals

// FIGURE_BIRDS: OG figure_birds_action (0x0049B750).

[export]
function run_test() {
    test_reload_city_session()
    let bird = create_figure(FigureType.birds, int2(12, 14))
    check_appears(bird)
    check_rest_ends(bird, AnimalAction.move)
    check_dies(bird)
    check_scared_by_damage(FigureType.birds)
}
