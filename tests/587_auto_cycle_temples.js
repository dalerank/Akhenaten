// Auto-cycle temples and shrines (Enhanced, gameui_auto_cycle_temples, default off), Augustus style: after each
// placed temple the planner switches to the next god's temple (shrines likewise), skipping gods the scenario
// does not allow; the rotate and look keys step the same cycle. Off: the planner keeps the god the player picked.

var __test587_ok = false
var __test587_prev = {}
var TEST587_FLAGS = ['gameui_auto_cycle_temples', 'gameui_rotate_manually']
var TEST587_TEMPLES = [BUILDING_TEMPLE_OSIRIS, BUILDING_TEMPLE_RA, BUILDING_TEMPLE_PTAH, BUILDING_TEMPLE_SETH, BUILDING_TEMPLE_BAST]
var TEST587_SHRINES = [BUILDING_SHRINE_OSIRIS, BUILDING_SHRINE_RA, BUILDING_SHRINE_PTAH, BUILDING_SHRINE_SETH, BUILDING_SHRINE_BAST]

function test587_restore() {
    for (var i = 0; i < TEST587_FLAGS.length; i++) {
        game_features.set(TEST587_FLAGS[i], __test587_prev[TEST587_FLAGS[i]])
    }
}

function test587_fail(msg) {
    __log_info_native('[test:587] FAIL: ' + msg)
    test_planner_exit_build_mode()
    test587_restore()
    __test_signal_ready()
}

function test587_row_tiles(type, step, count) {
    var center = test_find_buildable_tile(type)
    if (!center || !test_planner_enter_build_mode(type)) {
        return null
    }
    var tiles = []
    for (var dy = 0; dy < 6 * step && tiles.length < count; dy += step) {
        for (var dx = 0; dx < 6 * step && tiles.length < count; dx += step) {
            var t = { x: center.x + dx, y: center.y + dy }
            city_planner.update(t.x, t.y)
            if (city_planner.can_be_placed() == CAN_PLACE) {
                tiles.push(t)
            }
        }
    }
    test_planner_exit_build_mode()
    return tiles.length == count ? tiles : null
}

// keys_before: placement index -> 'rotate' or 'variant' pressed once before that placement.
function test587_place_row(type, step, count, keys_before) {
    var tiles = test587_row_tiles(type, step, count)
    if (!tiles || !test_planner_enter_build_mode(type)) {
        return null
    }
    var placed = []
    for (var i = 0; i < tiles.length; i++) {
        var key = keys_before ? keys_before[i] : null
        if (key == 'rotate') {
            emit event_rotate_building { value: 1 }
            __test_process_events()
        } else if (key == 'variant') {
            emit event_change_building_variant { value: 1 }
            __test_process_events()
        }
        var t = tiles[i]
        city_planner.update(t.x, t.y)
        city_planner.construction_start(t.x, t.y)
        city_planner.construction_update(t.x, t.y)
        city_planner.construction_finalize()
        var bid = city_planner.last_created_building_id()
        city_planner.validate_last_created()
        if (!bid) {
            test_planner_exit_build_mode()
            return null
        }
        placed.push(__building_type(bid))
    }
    placed.push(city_planner.build_type)
    test_planner_exit_build_mode()
    return placed
}

function test587_expect(tag, got, expected) {
    if (!got) {
        test587_fail(tag + ': could not place the row')
        return false
    }
    __log_info_native('[test:587] ' + tag + ': ' + got.join(' '))
    if (got.join(' ') != expected.join(' ')) {
        test587_fail(tag + ': expected ' + expected.join(' ') + ' got ' + got.join(' '))
        return false
    }
    return true
}

function run_test() {
    for (var f = 0; f < TEST587_FLAGS.length; f++) {
        __test587_prev[TEST587_FLAGS[f]] = game_features.get(TEST587_FLAGS[f])
    }
    __log_info_native('[test:587] auto-cycle temples and shrines')
    if (game_features.default('gameui_auto_cycle_temples')) {
        test587_fail('gameui_auto_cycle_temples must default OFF')
        return
    }

    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)
    for (var g = 0; g < 5; g++) {
        __scenario_building_allow(TEST587_TEMPLES[g], true)
        __scenario_building_allow(TEST587_SHRINES[g], true)
    }
    __scenario_building_allow(BUILDING_TEMPLE_PTAH, false)
    game_features.set('gameui_rotate_manually', false)

    var T = TEST587_TEMPLES
    var S = TEST587_SHRINES
    game_features.set('gameui_auto_cycle_temples', false)
    if (!test587_expect('off', test587_place_row(T[0], 4, 3), [T[0], T[0], T[0], T[0]])) {
        return
    }
    __log_marker('test587_off_same_god')

    game_features.set('gameui_auto_cycle_temples', true)
    if (!test587_expect('temples', test587_place_row(T[0], 4, 5), [T[0], T[1], T[3], T[4], T[0], T[1]])) {
        return
    }
    __log_marker('test587_temples_cycle_skip')

    var keys = { 1: 'rotate', 2: 'variant' }
    if (!test587_expect('shrines', test587_place_row(S[0], 2, 4, keys), [S[0], S[2], S[4], S[0], S[1]])) {
        return
    }
    __log_marker('test587_shrines_manual')

    if (!test_planner_enter_build_mode(BUILDING_TEMPLE_COMPLEX_OSIRIS)) {
        test587_fail('temple complex build mode')
        return
    }
    emit event_change_building_variant { value: 1 }
    __test_process_events()
    emit event_rotate_building { value: 1 }
    __test_process_events()
    var complex_type = city_planner.build_type
    test_planner_exit_build_mode()
    if (complex_type != BUILDING_TEMPLE_COMPLEX_OSIRIS) {
        test587_fail('temple complex must keep its god, got ' + complex_type)
        return
    }
    __log_marker('test587_complex_kept')

    test587_restore()
    __test587_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test587_ok
        && __test_find_inlog('[test-marker] test587_off_same_god')
        && __test_find_inlog('[test-marker] test587_temples_cycle_skip')
        && __test_find_inlog('[test-marker] test587_shrines_manual')
        && __test_find_inlog('[test-marker] test587_complex_kept')
}
