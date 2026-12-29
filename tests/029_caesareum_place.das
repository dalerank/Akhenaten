require tests/monuments

let CAESAREUM = BuildingType.caesareum
let SECOND = int2(20, 60)
let PART_SIZE = 5
let LAST_STAGE = 18

[export]
function run_test() {
    start_monument_city()
    let crossed = map_center()
    check_equal(test_placement(CAESAREUM, crossed), CAN_PLACE, "a free site")
    test_make_road(crossed.x + 6, crossed.y - 7)
    check_not_equal(test_placement(CAESAREUM, crossed), CAN_PLACE, "a site with a road")

    let center = map_center() + int2(20, 0)
    check_second_site(CAESAREUM, SECOND)
    let caesareum = place_free_monument(CAESAREUM, center, 9)
    check_no_second(CAESAREUM, SECOND)
    let parts <- monument_parts(caesareum)
    for (part, i in parts, count()) {
        check_equal(building_tile(part), center - int2(7) + PART_SIZE * int2(i / 3, i % 3), "the tile of the part {i}")
    }

    check_equal(test_caesareum_stage(caesareum), 0, "the first stage")
    check_equal(test_caesareum_progress(caesareum), 5, "the first progress")
    check_equal(test_caesareum_material(caesareum), 38 * 400, "the marble for the caesareum")
    check_equal(test_caesareum_block_resource(caesareum), int(Resource.marble), "the blocks of the first stage")
    check_trades(caesareum, false, true)
    for (wakes in fixed_array(0, 1, 0, 1)) {
        check_equal(test_caesareum_sled_arrived(caesareum), wakes, "every second sled wakes the stonemason")
    }

    let gate = building_tile(caesareum) + int2(8, 15)
    let mason = create_figure(FigureType.stonemason, gate)
    let carpenter = create_figure(FigureType.carpenter, gate)
    check(test_caesareum_claim(caesareum, mason) != 0, "the stonemason takes the caesareum")
    check_equal(test_caesareum_worker(caesareum), mason, "the worker of the caesareum")
    check_equal(work_ticks() { return test_caesareum_work(caesareum, mason); }, 700, "the ticks of the first stage")
    check_equal(test_caesareum_stage(caesareum), 1, "the stage after the first spot")
    check_equal(test_caesareum_worker(caesareum), 0, "the worker after the first spot")

    test_caesareum_set_stage(caesareum, 2)
    check_trades(caesareum, true, true)
    check_equal(work_ticks() { return test_caesareum_work(caesareum, carpenter); }, 400, "the ticks of the carpenter")
    check_equal(test_caesareum_stage(caesareum), 2, "the stage with one spot left")
    check_trades(caesareum, false, true)
    for (_ in range(100)) {
        test_caesareum_work(caesareum, mason)
    }
    check_equal(test_caesareum_spot_work(caesareum, 3), 600, "the work of the stonemason")
    check_survives_save(caesareum)
    check_equal(test_caesareum_spot_work(caesareum, 3), 600, "the work of the stonemason after the load")
    check_equal(test_caesareum_spot_work(caesareum, 2), 0, "the work of the carpenter after the load")

    let before <- part_images(caesareum)
    if (before[0] > 0 && before[0] != before[1]) {
        test_caesareum_set_stage(caesareum, 5)
        let image = test_building_current_image(caesareum)
        check(image > 0 && image != before[0], "the image of the stage 5")
    }

    test_caesareum_set_stage(caesareum, LAST_STAGE)
    check_equal(test_caesareum_block_resource(caesareum), int(Resource.granite), "the blocks of the last stage")
    check_equal(test_caesareum_material(caesareum), 2 * 400, "the granite for the last stage")
    let last_mason = create_figure(FigureType.stonemason, gate)
    check_equal(work_ticks() { return test_caesareum_work(caesareum, last_mason); }, 550, "the ticks of the last stage")
    for (part in parts) {
        check_equal(test_monument_phase(part), FINISHED, "the stage of the finished part {part}")
    }
    check_equal(test_caesareum_progress(caesareum), 100, "the last progress")
    check_trades(caesareum, false, false)
}
