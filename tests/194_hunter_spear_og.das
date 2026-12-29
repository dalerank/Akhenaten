require tests/animals

// FIG_HUNTER / FIG_HUNTER_SPEAR: the OG spear marks its prey as hunted without a loss of health,
// then the hunter goes to pick it up.

[export]
function run_test() {
    let hunt = start_hunt(FigureType.ostrich_hunter, FigureType.ostrich, 2)
    for (_ in range(800)) {
        if (figure_get_action_state(hunt.hunter) != int(OstrichHunterAction.hunt)) {
            test_figure_set_speed(hunt.prey, 0)
            test_run_ticks(1)
        }
    }
    check_equal(figure_get_action_state(hunt.hunter), int(OstrichHunterAction.hunt), "the hunter hunts")

    let spear = test_hunter_force_shot(hunt.hunter)
    check(spear != 0, "a spear is thrown")
    let damage = test_figure_get_damage(hunt.prey)
    for (_ in range(40)) {
        if (test_figure_is_alive(spear) == 1) {
            test_figure_action_perform(spear)
        }
    }
    check_action(hunt.prey, AnimalAction.dying, "the prey under the spear")
    check_equal(test_figure_get_damage(hunt.prey), damage, "the damage of the prey")
    check_equal(figure_get_action_state(hunt.hunter), int(OstrichHunterAction.going_to_pickup_point),
        "the hunter goes to the prey")
}
