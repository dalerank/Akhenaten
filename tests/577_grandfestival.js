function grandfestival_blessing_after(feature) {
    game_features.set('gameplay_change_grandfestival', feature)
    __test_set_god_blessing_done(GOD_RA, true)
    __city_festival.planned_god = GOD_RA
    __city_festival.planned_size = FESTIVAL_GRAND
    __das_call('hold_festival')
    return __test_god_blessing_done(GOD_RA)
}

function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(1000000)
    __camera_rotate_north()
    __test_set_god_status(GOD_RA, 1)

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    for (var x = cx - 10; x <= cx + 10; x++) {
        terrain.add({ x: x, y: cy }, TERRAIN_ROAD)
    }
    for (var d = -2; d <= 2; d++) {
        terrain.add({ x: cx + 2, y: cy + d }, TERRAIN_ROAD)
    }
    var square = test_building_place(BUILDING_FESTIVAL_SQUARE, cx, cy - 2)
    __test_run_ticks(1)

    var og = grandfestival_blessing_after(false)
    var enhanced = grandfestival_blessing_after(true)
    __log_info_native('[test:grandfestival] square=' + square + ' blessing_done og=' + og + ' enhanced=' + enhanced)
    if (square && og == 1) {
        __log_marker('grandfestival_og_keeps_blessing_used_ok')
    }
    if (square && enhanced == 0) {
        __log_marker('grandfestival_grants_extra_blessing_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] grandfestival_og_keeps_blessing_used_ok')
        && __test_find_inlog('[test-marker] grandfestival_grants_extra_blessing_ok')
}
