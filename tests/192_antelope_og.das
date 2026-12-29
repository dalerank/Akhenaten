require tests/animals

// FIGURE_ANTELOPE: OG figure_antelope_action (0x0049C750).

[export]
function run_test() {
    test_reload_city_session()
    let antelope = create_figure(FigureType.antelope, int2(12, 14))
    check_appears(antelope)
    check_rest_ends(antelope, AnimalAction.move)
    check_dies(antelope)
    check_scared_by_damage(FigureType.antelope)
}
