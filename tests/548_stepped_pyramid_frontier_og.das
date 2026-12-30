require tests/pyramid_crews

[export]
function run_test() {
    let pyramid = start_crew(BuildingType.small_stepped_pyramid).pyramid
    building_at(pyramid).boost_engine_blocks(20)
    var ramps = 0
    for (part in block_states(pyramid)) {
        ramps += part.ramps.x > 0 ? 1 : 0
    }
    check(ramps > 0, "a ramp after 20 blocks")

    while (pyramid_remaining_blocks(pyramid) > 0 && building_at(pyramid).boost_engine_blocks(10) > 0) {}
    check_equal(pyramid_remaining_blocks(pyramid), 0, "the blocks the pyramid still wants")
    for (part, i in block_states(pyramid), count()) {
        check_equal(part.stage, 1, "the stage of the part {i}")
        check_equal(part.layer, part.target_layers, "the layers of the part {i}")
    }
}
