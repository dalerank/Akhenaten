require tests/pyramid_crews

[export]
function run_test() {
    var crew = start_delivery(MUDBRICK)
    wait_for_train(crew)
    wait_for_delivery(crew.laborer)
    check(!in_action(crew.mason, Bricklayer.wait_for_block), "the bricklayer has its block")
    check_train(crew.laborer, "after the delivery")
    check(ticks_until(60) { return !in_action(crew.laborer, Laborer.delivered); } > 0, "the rest after the delivery ends")
    test_figures_update()
    check_no_sleds("after the rest")

    let laborer = create_laborer(crew.camp, crew.tile + int2(12, 8))
    load_sled(laborer, crew.pyramid, Resource.bricks)
    check_train(laborer, "on the way to the pyramid")
    var train <- sled_train(laborer)
    test_figure_set_action(laborer, int(Laborer.to_yard))
    act(train)
    check_no_sleds("of a laborer on the way to a yard")

    load_sled(laborer, crew.pyramid, Resource.bricks)
    let puller = sled_train(laborer)[0]
    let sled = last_sled(laborer)
    figure_at(sled).leading_figure_id := laborer
    test_figure_set_action(laborer, int(Laborer.sled_to_tomb))
    test_figure_action_perform(puller)
    test_figure_action_perform(sled)
    check(!lives(puller), "the puller leaves on the way to a tomb")
    check(lives(sled), "the sled goes on to the tomb")
}
