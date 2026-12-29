require tests/monuments

let TEMPLE = BuildingType.sun_temple
let SECOND = int2(20, 60)
let STAGE_WORK = 260
let WORKED = 100

[export]
function run_test() {
    start_monument_city()
    stock_yard(Resource.sandstone, 440, map_center())
    check_second_site(TEMPLE, SECOND)
    let temple = place_monument(TEMPLE, int2(40), 100)
    check_equal(test_yards_stored_staffed(Resource.sandstone), 220, "the sandstone after the temple")
    check_equal(test_sun_temple_stage(temple), 0, "the first stage")
    check_trades(temple, true, false)

    let carpenter = create_figure(FigureType.carpenter, building_tile(temple) + int2(0, 6))
    for (_ in range(WORKED)) {
        check_equal(test_sun_temple_work(temple, carpenter), 0, "the carpenter stays at work")
    }
    check_spot(temple, carpenter)
    check_survives_save(temple)
    check_spot(temple, carpenter)
    check_equal(work_ticks() { return test_sun_temple_work(temple, carpenter); }, STAGE_WORK - WORKED, "the ticks after the load")
    check_equal(test_sun_temple_stage(temple), 1, "the stage after the carpenter")

    test_monument_set_phase(temple, FINISHED)
    check_no_second(TEMPLE, SECOND)
}

function check_spot(temple, carpenter : int) {
    check_equal(test_sun_temple_spot_work(temple, 0), STAGE_WORK - WORKED, "the work left at the first spot")
    check_equal(test_sun_temple_spot_figure(temple, 0), carpenter, "the carpenter of the first spot")
}
