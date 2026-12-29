require tests/integral_test

// Pyramid block-engine state (remaining blocks, per-part blocks) survives save/load.

let PYRAMID = BuildingType.small_stepped_pyramid
let SAVE = "test_278_stepped_blocks.svx"
let BLOCK_PHASE = 2

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(500000)

    let center = map_center()
    var pyramid = 0
    for (tile in fixed_array(center - int2(4), center, int2(40), int2(30))) {
        if (pyramid == 0) {
            pyramid = test_building_place(PYRAMID, tile)
        }
    }
    if (!check(pyramid != 0, "the pyramid is placed")) {
        return
    }

    test_monument_set_phase(pyramid, BLOCK_PHASE)
    pyramid_start_block_phase(pyramid)
    check_equal(test_monument_boost_blocks(pyramid, 10), 10, "placed blocks")
    check_equal(pyramid_remaining_blocks(pyramid), 110, "remaining blocks before the save")

    check(test_save_memory(SAVE) && test_load_memory(SAVE), "the save and the load")
    test_drop_memory_save(SAVE)
    test_pump_frames(20)
    check_equal(pyramid_remaining_blocks(pyramid), 110, "remaining blocks after the load")
}
