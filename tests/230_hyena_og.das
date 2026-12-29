require tests/animals

// FIGURE_HYENA: OG wild_predator_action(WILD_HYENA).

[export]
function run_test() {
    test_reload_city_session()
    let hyena = create_figure(FigureType.hyena, int2(12, 14))
    check_appears(hyena)
    check_choice(hyena)
    set_animal(hyena, AnimalAction.idle, 0)
    test_figure_action_perform(hyena)
    check_action(hyena, AnimalAction.choose, "after the idle wait")
    check_dies(hyena)
    check_chase_ends(FigureType.hyena, 20)

    city_remove_figures(int(FigureType.hyena))
    let lost = create_figure(FigureType.hyena, int2(30, 30))
    test_figure_set_action(lost, int(AnimalAction.return_to_herd))
    test_figure_action_perform(lost)
    check_action(lost, [AnimalAction.rest, AnimalAction.walk], "on the way to the herd")
    check_fight(FigureType.hyena)
}
