require tests/animals

// FIGURE_CROCODILE: OG figure_crocodile_action (0x0049D0F0). For a crocodile the idle action is the way to the water.

[export]
function run_test() {
    test_reload_city_session()
    let crocodile = create_figure(FigureType.crocodile, int2(12, 14))
    check_appears(crocodile)
    check_choice(crocodile)
    check_rest_ends(crocodile, AnimalAction.walk)
    check_dies(crocodile)
    check_chase_ends(FigureType.crocodile, 1)
    check_fight(FigureType.crocodile)
}
