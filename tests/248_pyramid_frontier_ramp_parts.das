require tests/pyramid_crews

[export]
function run_test() {
    let pyramid = start_crew(MUDBRICK).pyramid
    let part = test_pyramid_boost_until_ramp(pyramid)
    if (!check(part != 0, "a part that waits for a ramp")) {
        return
    }
    test_pyramid_level_layer(part)
    check(test_pyramid_part_needs_ramp(part) != 0, "the part needs its ramp")
    check(test_pyramid_frontier_index(pyramid, part) >= 0, "the part stays in the frontier")

    let bricklayer = create_figure(FigureType.bricklayer, CREW_SITE + int2(0, 3))
    building_at(pyramid).add_workers(*figure_at(bricklayer))
    let claimed = pyramid_claim_bricklayer_task(bricklayer)
    check_not_equal(claimed, part, "the part of the bricklayer")
    check(claimed != 0 && test_pyramid_part_needs_ramp(claimed) == 0, "the part of the bricklayer needs no ramp")
}
