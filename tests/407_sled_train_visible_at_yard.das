require tests/pyramid_crews

[export]
function run_test() {
    set_feature("gameplay_enhanced_walker_move_boost", false)
    let crew = start_delivery(MUDBRICK)
    wait_for_train(crew)
    var train <- sled_train(crew.laborer)
    let start = figure_get_tile(train[0])
    for (tick in range(12)) {
        test_figures_update()
        for (member, i in train, count(1)) {
            check(lives(member), "the member {i} of the train lives")
            check_equal(figure_get_tile(member), start, "the tile of the member {i} at the tick {tick}")
            check(test_figure_is_visible(member) != 0, "the member {i} is seen at the tick {tick}")
        }
    }
}
