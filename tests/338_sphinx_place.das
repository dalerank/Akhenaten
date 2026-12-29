require tests/monuments

let SPHINX = BuildingType.sphinx
let ARTISANS = "gameplay_sphinx_artisans"
let SECOND = int2(20, 60)
let PART_SIZE = 6
let PAINTING = 16

function check_spot(sphinx, mason, ticks, stage : int) {
    check_equal(work_ticks() { return test_sphinx_work(sphinx, mason); }, ticks, "the ticks of the spot")
    check_equal(test_monument_phase(sphinx), stage, "the stage after the spot")
}

function check_art(sphinx : int) {
    test_sphinx_set_stage(sphinx, 4)
    let before <- part_images(sphinx)
    if (before[0] <= 0 || before[0] == before[1]) {
        return
    }
    test_sphinx_set_stage(sphinx, 5)
    var changed = 0
    for (image, old in part_images(sphinx), before) {
        changed += image != old ? 1 : 0
    }
    check_equal(changed, 1, "the parts that change after the stage 4")
    for (stage in range(1, PAINTING + 1)) {
        test_sphinx_set_stage(sphinx, stage)
        for (image, part in part_images(sphinx), count()) {
            check(image > 0, "the image of the part {part} at the stage {stage}")
        }
    }
}

[export]
function run_test() {
    set_feature(ARTISANS, false)
    start_monument_city()
    let tile = map_center() - int2(9, 3)
    check_second_site(SPHINX, SECOND)
    let sphinx = place_free_monument(SPHINX, tile, 3)
    check_no_second(SPHINX, SECOND)
    for (part, i in monument_parts(sphinx), count()) {
        check_equal(building_tile(part), tile + int2(PART_SIZE * i, 0), "the tile of the part {i}")
    }
    check_equal(test_sphinx_stage(sphinx), 1, "the first stage")
    check_trades(sphinx, true, false)

    let gate = tile + int2(0, 7)
    let carpenter = create_figure(FigureType.carpenter, gate)
    let mason = create_figure(FigureType.stonemason, gate)
    check_spot(sphinx, carpenter, 500, 2)
    test_sphinx_set_stage(sphinx, 4)
    check_spot(sphinx, mason, 600, 4)
    check_trades(sphinx, false, true)
    check_spot(sphinx, mason, 800, 4)
    check_spot(sphinx, mason, 400, 5)

    for (_ in range(100)) {
        test_sphinx_work(sphinx, mason)
    }
    let left = test_sphinx_spot_work(sphinx, 6)
    check_survives_save(sphinx)
    check_equal(test_sphinx_spot_work(sphinx, 6), left, "the work of the spot 6 after the load")
    check_equal(test_sphinx_spot_work(sphinx, 3), 0, "the work of the spot 3 after the load")
    check_art(sphinx)

    test_sphinx_set_stage(sphinx, PAINTING - 1)
    check_spot(sphinx, mason, 450, FINISHED)
    set_feature(ARTISANS, true)
    test_sphinx_set_stage(sphinx, PAINTING - 1)
    check_spot(sphinx, mason, 450, PAINTING)
    test_monument_add_resource(sphinx, Resource.paint, 400)
    test_monument_add_resource(sphinx, Resource.clay, 400)
    test_building_update_day(sphinx)
    check_equal(test_monument_phase(sphinx), FINISHED, "the stage of the painted sphinx")
    check_info_window(sphinx)
    if (has_art(sphinx)) {
        test_camera_center_building(sphinx)
        test_pump_frames(4)
        check_screenshot(SCREENSHOT_DISPLAY, "338_sphinx")
    }
}
