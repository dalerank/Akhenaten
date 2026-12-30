require tests/pyramid_crews

let FLEE = "gameplay_change_sled_pullers_flee"
let RUNAWAY = 132

[export]
function run_test() {
    var crew = start_delivery(MUDBRICK)
    wait_for_train(crew)
    var train <- sled_train(crew.laborer)
    let sled = last_sled(crew.laborer)
    let at = figure_get_tile(train[0])

    let fight = at + int2(6)
    let puller = create_figure(FigureType.sled_puller, fight)
    let mummy = create_figure(FigureType.mummy, fight)
    check(test_figure_combat_attack_at(mummy, fight.x, fight.y) != 0, "a fight with a puller")
    test_figure_kill(mummy)
    test_figure_kill(puller)

    let sled_tile = figure_get_tile(sled)
    let enemy = create_figure(FigureType.enemy_barbarian_archer, at + int2(2, 0))
    set_feature(FLEE, false)
    act(train)
    check_train(crew.laborer, "with an enemy near and the option off")

    set_feature(FLEE, true)
    test_figure_action_perform(train[0])
    for (member, i in train, count(1)) {
        if (member != sled) {
            check(lives(member), "the puller {i} lives")
            check_equal(test_figure_get_action(member), RUNAWAY, "the action of the puller {i}")
        }
    }
    check_action(sled, Sled.dropped, "of the sled without pullers")
    check_carries(sled, Resource.bricks)
    check_equal(test_figure_carrying_amount(sled), LOAD, "the load of the dropped sled")
    check_action(crew.laborer, Laborer.idle, "of the laborer without its sled")
    check_not_equal(int(figure_at(crew.mason).leading_figure_id), crew.laborer, "the laborer the bricklayer waits for")

    test_figure_kill(enemy)
    for (_ in range(50)) {
        test_figures_update()
    }
    check(lives(sled), "the dropped sled stays")
    check_equal(figure_get_tile(sled), sled_tile, "the tile of the dropped sled")
    check_action(sled, Sled.dropped, "of the dropped sled later")
    check_equal(test_figure_carrying_amount(sled), LOAD, "the load of the dropped sled later")
}
