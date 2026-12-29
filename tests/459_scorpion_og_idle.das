require tests/animals

// FIGURE_SCORPION idle cycle: OG wild_predator_action(WILD_SCORPION) SPAWNED / CHOOSE / IDLE / REST
// (wild_walk_near_herd) / WALK with the wild_predators scorpion row (rest_base 0, rest_range 100, also on arrival;
// no_tile_wait -1 draws % 100).

function check_no_free_spot(scorpion : int) {
    for (i in range(16)) {
        map_terrain_add(roaming_spot(scorpion, i), TERRAIN_GARDEN)
    }
    set_animal(scorpion, AnimalAction.rest, 1)
    let numbers <- next_random(2)
    test_figure_action_perform(scorpion)
    check_action(scorpion, AnimalAction.rest, "with every spot blocked")
    check_equal(test_figure_get_wait_ticks(scorpion), numbers[1] % 100, "the wait with every spot blocked")
    for (i in range(16)) {
        map_terrain_remove(roaming_spot(scorpion, i), TERRAIN_GARDEN)
    }
}

[export]
function run_test() {
    test_reload_city_session()
    let scorpion = create_lone_animal(FigureType.scorpion)
    check_idle_cycle(scorpion, RestRules())
    check_no_free_spot(scorpion)

    check_animation(scorpion, AnimalAction.choose, "choose")
    check_animation(scorpion, AnimalAction.walk, "walk")
    check_animation(scorpion, AnimalAction.prowl, "walk")
    check_animation(scorpion, AnimalAction.chase, "walk")
    check_animation(scorpion, AnimalAction.rest, "idle")
    check_animation(scorpion, AnimalAction.idle, "idle")
    check_animation(scorpion, AnimalAction.look_for_prey, "look")
}
