require tests/animals

// FIGURE_LION idle cycle: OG wild_predator_action(WILD_LION) SPAWNED / CHOOSE / IDLE / REST (wild_walk_near_herd) /
// WALK with the wild_predators lion row (rest_base 150, rest_range 200, also on arrival).

[export]
function run_test() {
    test_reload_city_session()
    let lion = create_lone_animal(FigureType.lion)
    check_idle_cycle(lion, RestRules(base = 150, arrival_base = 150, random = 200))

    check_animation(lion, AnimalAction.choose, "choose")
    check_animation(lion, AnimalAction.walk, "walk")
    check_animation(lion, AnimalAction.return_to_herd, "walk")
    check_animation(lion, AnimalAction.rest, "rest")
    check_animation(lion, AnimalAction.idle, "idle")
    check_animation(lion, AnimalAction.look_for_prey, "idle")
}
