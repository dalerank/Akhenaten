require tests/animals

// FIGURE_OSTRICH: OG figure_ostrich_action (0x0049BD40).

[export]
function run_test() {
    test_reload_city_session()
    let ostrich = create_figure(FigureType.ostrich, int2(12, 14))
    check_appears(ostrich)
    check_rest_ends(ostrich, AnimalAction.move)
    check_dies(ostrich)
    check_scared_by_damage(FigureType.ostrich)
}
