// Abu Simbel config tables (abu_simbel.das) hold together, seen through the placed monument: 16 parts of size
// 3 or 6, 56 stages with work for one trade each, every one of the 12 scaffolds raised and lowered once.

function t325_paint_site(ox, oy) {
    for (var dy = -13; dy <= 11; dy++) {
        for (var dx = -7; dx <= 8; dx++) {
            var t = { x: ox + dx, y: oy + dy }
            terrain.remove(t, TERRAIN_NOT_CLEAR | TERRAIN_FLOODPLAIN | TERRAIN_ROCK_NEAR_MONUMENT)
            if (dx >= -5 && dx <= 3 && dy >= -11 && dy <= 9) {
                terrain.add(t, TERRAIN_ROCK | TERRAIN_ROCK_NEAR_MONUMENT)
            }
        }
    }
}

function t325_check() {
    test_reload_city_session('data/default.map')
    __scenario_building_allow(BUILDING_ABU_SIMBEL, true)
    var ox = (__scenario_map.width / 2) | 0
    var oy = (__scenario_map.height / 2) | 0
    t325_paint_site(ox, oy)
    var bid = test_building_place(BUILDING_ABU_SIMBEL, ox, oy)
    if (!bid) {
        return 'place failed'
    }

    var parts = 0
    for (var id = bid; id; id = city.get_building(id).next_part_building_id) {
        var size = city.get_building(id).size
        if (size != 3 && size != 6) {
            return 'part ' + parts + ' has size ' + size
        }
        parts++
    }
    if (parts != 16) {
        return '16 parts expected, got ' + parts
    }

    var total = city.get_monument(bid).phases_total()
    if (total != 56) {
        return '56 stages expected, got ' + total
    }
    var raised = 0
    var lowered = 0
    for (var s = 0; s < total; s++) {
        __test_abu_simbel_set_stage(bid, s)
        if (!(__test_abu_simbel_spot_work(bid) > 0)) {
            return 'stage ' + s + ' has no work'
        }
        if (__test_abu_simbel_needs(bid, FIGURE_CARPENTER) + __test_abu_simbel_needs(bid, FIGURE_STONEMASON) != 1) {
            return 'stage ' + s + ' needs one trade'
        }
        var before = __test_abu_simbel_scaffolds_raised(bid)
        __test_abu_simbel_set_stage(bid, s + 1)
        var step = __test_abu_simbel_scaffolds_raised(bid) - before
        raised += step > 0 ? step : 0
        lowered -= step < 0 ? step : 0
    }
    if (raised != 12 || lowered != 12) {
        return 'scaffolds raised ' + raised + ' and lowered ' + lowered + ' times, expected 12'
    }
    return ''
}

function run_test() {
    __log_info_native('[test:325] abu simbel config tables')
    var err = t325_check()
    if (err) {
        __log_info_native('[test:325] FAIL: ' + err)
    } else {
        __log_marker('t325_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] t325_ok')
}
