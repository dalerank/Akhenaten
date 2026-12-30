require tests/pyramid_crews

[export]
function run_test() {
    let pyramid = start_crew(MUDBRICK).pyramid
    let first = create_figure(FigureType.bricklayer, CREW_SITE + int2(0, 3))
    let second = create_figure(FigureType.bricklayer, CREW_SITE + int2(1, 3))
    check(test_pyramid_park_pair_masons(pyramid, first, second) != 0, "a pair of bricklayers")
    check_action(first, Bricklayer.wait_for_block, "before the block")
    check_action(second, Bricklayer.wait_for_block, "of the partner before the block")
    pyramid_laborer_wake_mason(first)
    check_action(first, Bricklayer.work, "after the block")
    check_action(second, Bricklayer.work, "of the partner after the block")
}
