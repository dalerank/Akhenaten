require tests/animals

// FIGURE_HIPPO: OG figure_hippo_action. For a hippo the idle action is the way to the water.

[export]
function run_test() {
    test_reload_city_session()
    let hippo = create_figure(FigureType.hippo, int2(12, 14))
    check_appears(hippo)
    check_choice(hippo)
    check_rest_ends(hippo, AnimalAction.walk)
    check_dies(hippo)
    check_chase_ends(FigureType.hippo, 1)

    let waiting = create_figure(FigureType.hippo, int2(24, 24))
    set_animal(waiting, AnimalAction.animate, 20)
    test_figure_action_perform(waiting)
    check_action(waiting, AnimalAction.animate, "while the animation waits")
    check_fight(FigureType.hippo)
}
