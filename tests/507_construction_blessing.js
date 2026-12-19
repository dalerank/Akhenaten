var GOD_PTAH = 2
var test507_feat_prev = false

function test507_place_mastaba() {
    if (!__scenario_building_allowed(BUILDING_SMALL_MASTABA)) {
        __scenario_building_allow(BUILDING_SMALL_MASTABA, true)
    }
    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    var candidates = [
        {x: cx - 5, y: cy - 2}, {x: cx - 5, y: cy}, {x: 40, y: 40}, {x: 30, y: 30}, {x: 20, y: 40},
        {x: 50, y: 50}, {x: 25, y: 55}, {x: 55, y: 25}, {x: 60, y: 40}, {x: 35, y: 60}
    ]
    var bid = 0
    for (var i = 0; i < candidates.length && !bid; i++) {
        bid = test_building_place(BUILDING_SMALL_MASTABA, candidates[i].x, candidates[i].y)
    }
    return bid ? parseInt(__test_monument_parts(bid).split(',')[0]) : 0
}

function test507_fail(msg) {
    __log_info_native('[test:507] FAIL: ' + msg)
    game_features.set('gameopt_pyramid_speedup', test507_feat_prev)
    __test_signal_ready()
}

function test507_to_bricks(head) {
    for (var i = 0; i < 2; i++) {
        __test_monument_set_all_progress(head, 200)
        __test_building_update_day(head)
    }
}

function test507_laid_after_blessing(head, command, ticks) {
    var before = __pyramid_remaining_blocks(head)
    __test_run_console_command(command)
    __test_run_ticks(ticks)
    return before - __pyramid_remaining_blocks(head)
}

function test507_prep_done(head) {
    var mon = new Monument(head)
    var tiles = 0
    var done = 0
    mon.foreach_tile(function(tile) {
        tiles++
        if (mon.tile_progress(tile) >= 200) {
            done++
        }
    })
    return __test_monument_phase(head) * tiles + done
}

function run_test() {
    __log_info_native('[test:507] construction blessing / pyramid speedup')
    test_reload_city_session('data/default.map')
    __test_set_treasury(500000)
    test507_feat_prev = game_features.get('gameopt_pyramid_speedup') === true
    game_features.set('gameopt_pyramid_speedup', false)

    var head = test507_place_mastaba()
    if (!head) {
        return test507_fail('place SMALL_MASTABA')
    }
    test507_to_bricks(head)
    __pyramid_start_block_phase(head)

    var laid = test507_laid_after_blessing(head, 'god_major_blessing ' + GOD_PTAH, 40)
    if (laid != 0) {
        return test507_fail('option off laid ' + laid)
    }
    __log_marker('construction_blessing_off_ok')

    game_features.set('gameopt_pyramid_speedup', true)

    laid = test507_laid_after_blessing(head, 'god_minor_blessing ptah', 40)
    if (laid != 10) {
        return test507_fail('minor below 50% laid ' + laid + ', want 10 parts')
    }
    __log_marker('construction_blessing_minor_full_ok')

    var msg_before = __city_message_count()
    laid = test507_laid_after_blessing(head, 'god_major_blessing ' + GOD_PTAH, 40)
    if (laid != 20) {
        return test507_fail('major below 50% laid ' + laid + ', want 10 parts x 2')
    }
    if (__city_message_count() <= msg_before) {
        return test507_fail('major below 50% posted no message')
    }
    __log_marker('construction_blessing_major_full_ok')

    laid = test507_laid_after_blessing(head, 'god_minor_blessing ptah', 40)
    if (laid != 0) {
        return test507_fail('minor at 50-75% laid ' + laid)
    }
    var before = __pyramid_remaining_blocks(head)
    __test_run_console_command('god_major_blessing ' + GOD_PTAH)
    __test_run_ticks(5)
    var diff = __test_save_roundtrip('test507_speedup')
    __test_run_ticks(40)
    laid = before - __pyramid_remaining_blocks(head)
    if (laid != 10) {
        return test507_fail('major at 50-75% across save/load laid ' + laid + ', want 10 (' + diff + ')')
    }
    __log_marker('construction_blessing_saveload_ok')
    laid = test507_laid_after_blessing(head, 'god_major_blessing ' + GOD_PTAH, 40)
    if (laid != 10) {
        return test507_fail('major at 50-75% laid ' + laid + ', want 10')
    }
    __log_marker('construction_blessing_half_level_ok')

    laid = test507_laid_after_blessing(head, 'god_major_blessing ' + GOD_PTAH, 40)
    if (laid != 0) {
        return test507_fail('major at 75% or more laid ' + laid)
    }
    __log_marker('construction_blessing_none_above_75_ok')

    test_reload_city_session('data/default.map')
    var site = test507_place_mastaba()
    if (!site) {
        return test507_fail('place SMALL_MASTABA for site preparation')
    }
    var prep_before = test507_prep_done(site)
    __test_run_console_command('god_major_blessing ' + GOD_PTAH)
    __test_run_ticks(60)
    var prepared = test507_prep_done(site) - prep_before
    if (prepared != 40) {
        return test507_fail('site preparation advanced ' + prepared + ' tiles, want 10 parts x 2 x 2')
    }
    __log_marker('construction_blessing_site_prep_ok')

    game_features.set('gameopt_pyramid_speedup', test507_feat_prev)
    __log_info_native('[test:507] done')
    __test_signal_ready()
}

function check_valid() {
    var required = [
        'construction_blessing_off_ok',
        'construction_blessing_major_full_ok',
        'construction_blessing_minor_full_ok',
        'construction_blessing_saveload_ok',
        'construction_blessing_half_level_ok',
        'construction_blessing_none_above_75_ok',
        'construction_blessing_site_prep_ok'
    ]
    for (var i = 0; i < required.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + required[i])) {
            __log_info_native('[test:507] missing marker: ' + required[i])
            return false
        }
    }
    return true
}
