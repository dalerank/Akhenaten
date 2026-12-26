// Well update_animation (well.das):
// play_animation follows necessity_status vs WELL_NECESSARY.
// update_month sets is_fancy from tile desirability without throwing.

var __test106_ok = false

function run_test() {
    __log_info_native('[test:106] well animation necessity')
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)

    // Wells require groundwater; --no-resource maps often have none.
    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    terrain.add({ x: cx, y: cy }, TERRAIN_GROUNDWATER)
    var bid = test_building_place(BUILDING_WELL, cx, cy)
    if (!bid) {
        bid = test_building_place(BUILDING_WELL, -1, -1)
    }
    if (!bid) {
        __log_info_native('[test:106] place failed')
        __test_signal_ready()
        return
    }

    var well = city.get_building(bid)
    if (!well) {
        __log_info_native('[test:106] FAIL: get_well returned null')
        __test_signal_ready()
        return
    }

    var status = __map_water_supply_is_well_unnecessary(bid, 2)
    var ev = { bid: bid }
    __test_building_call(ev.bid, 'update_animation')
    well = city.get_building(bid)

    var expect_on = (status == WELL_NECESSARY)
    if (well.play_animation != expect_on) {
        __log_info_native('[test:106] FAIL: play_animation=' + well.play_animation
            + ' status=' + status + ' expect_on=' + expect_on)
        __test_signal_ready()
        return
    }
    __log_marker('test106_animation_matches_necessity')

    try {
        __test_building_call(ev.bid, 'update_month')
    } catch (e) {
        __log_info_native('[test:106] FAIL: update_month threw ' + e)
        __test_signal_ready()
        return
    }
    well = city.get_building(bid)
    var expect_fancy = __desirability_at_tile(well.tile.x, well.tile.y) >= 30
    if (!!well.is_fancy != expect_fancy) {
        __log_info_native('[test:106] FAIL: is_fancy=' + well.is_fancy + ' expect=' + expect_fancy)
        __test_signal_ready()
        return
    }
    __log_marker('test106_update_month_ok')

    __test106_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test106_ok
        && __test_find_inlog('[test-marker] test106_animation_matches_necessity')
        && __test_find_inlog('[test-marker] test106_update_month_ok')
}
