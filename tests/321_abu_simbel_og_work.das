require tests/monuments

let LAST_CARPENTER_STAGE = 11
let FIRST_MASON_STAGE = 12
let NORTH_STATUE = 14
let STAGES = 56

function check_needs(monument, carpenters, stonemasons : int) {
    let stage = test_abu_simbel_stage(monument)
    check_equal(test_abu_simbel_needs(monument, FigureType.carpenter), carpenters, "the carpenters for the stage {stage}")
    check_equal(test_abu_simbel_needs(monument, FigureType.stonemason), stonemasons, "the stonemasons for the stage {stage}")
}

function check_art(monument : int) {
    test_abu_simbel_set_stage(monument, FIRST_MASON_STAGE)
    let before <- part_images(monument)
    if (before[NORTH_STATUE] <= 0) {
        return
    }
    test_abu_simbel_set_stage(monument, FIRST_MASON_STAGE + 1)
    for (image, old, part in part_images(monument), before, count()) {
        check_equal(image != old, part == NORTH_STATUE, "the image of the part {part} changes")
    }
    for (stage in range(STAGES + 1)) {
        test_abu_simbel_set_stage(monument, stage)
        for (image, part in part_images(monument), count()) {
            check(image > 0, "the image of the part {part} at the stage {stage}")
        }
    }
}

[export]
function run_test() {
    let monument = place_abu_simbel()
    let gate = map_center() + int2(7, -1)
    let carpenter = create_figure(FigureType.carpenter, gate)
    let mason = create_figure(FigureType.stonemason, gate)
    check_trades(monument, true, false)
    check_needs(monument, 1, 0)
    check_equal(test_abu_simbel_work(monument, mason), 1, "a stonemason leaves the stage of a carpenter")
    check_equal(test_abu_simbel_spot_work(monument), 200, "the work after the stonemason")
    check_equal(work_ticks() { return test_abu_simbel_work(monument, carpenter); }, 200, "the ticks of the first stage")
    check_equal(test_abu_simbel_stage(monument), 1, "the stage after the first carpenter")
    check_equal(test_abu_simbel_spot_work(monument), 200, "the work of the second stage")

    test_abu_simbel_set_stage(monument, LAST_CARPENTER_STAGE)
    check_trades(monument, true, false)
    check_equal(test_abu_simbel_spot_work(monument), 400, "the work of the last carpenter")
    test_abu_simbel_set_stage(monument, FIRST_MASON_STAGE)
    check_trades(monument, false, true)
    for (_ in range(300)) {
        test_abu_simbel_work(monument, mason)
    }
    check_equal(test_abu_simbel_spot_work(monument), 1250, "the work left to the first stonemason")
    check_survives_save(monument)
    check_equal(test_abu_simbel_spot_work(monument), 1250, "the work left after the load")
    check_art(monument)

    test_abu_simbel_set_stage(monument, STAGES - 1)
    check_equal(test_abu_simbel_progress(monument), 98, "the progress before the last stage")
    check_equal(work_ticks() { return test_abu_simbel_work(monument, mason); }, 400, "the ticks of the last stage")
    check_equal(test_monument_phase(monument), FINISHED, "the stage of the finished Abu Simbel")
    check_equal(test_abu_simbel_progress(monument), 100, "the last progress")
    check_needs(monument, 0, 0)
}
