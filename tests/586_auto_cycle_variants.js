// Auto-cycle building looks (Enhanced, gameui_auto_cycle_variants, default off): every statue placed in one
// build session takes the next look the variant step gives; the rotate key moves the cycle along by hand.
// Off: every statue of a row keeps the same look.

var __test586_ok = false
var __test586_prev = {}
var TEST586_FLAGS = ['gameui_auto_cycle_variants', 'gameplay_change_statue_variants']

function test586_restore() {
    for (var i = 0; i < TEST586_FLAGS.length; i++) {
        game_features.set(TEST586_FLAGS[i], __test586_prev[TEST586_FLAGS[i]])
    }
}

function test586_fail(msg) {
    __log_info_native('[test:586] FAIL: ' + msg)
    test_planner_exit_build_mode()
    test586_restore()
    __test_signal_ready()
}

function test586_row_tiles(type, count) {
    var center = test_find_buildable_tile(type)
    if (!center || !test_planner_enter_build_mode(type)) {
        return null
    }
    var tiles = []
    for (var dy = 0; dy < 20 && tiles.length < count; dy += 2) {
        for (var dx = 0; dx < 20 && tiles.length < count; dx += 2) {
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

// rotate_before: placement index -> rotate key presses before that placement.
function test586_place_row(type, count, rotate_before) {
    var tiles = test586_row_tiles(type, count)
    if (!tiles) {
        return null
    }
    if (!test_planner_enter_build_mode(type)) {
        return null
    }
    var looks = []
    for (var i = 0; i < tiles.length; i++) {
        var presses = rotate_before && rotate_before[i] ? rotate_before[i] : 0
        for (var r = 0; r < presses; r++) {
            emit event_rotate_building { value: 1 }
            __test_process_events()
        }
        var t = tiles[i]
        city_planner.update(t.x, t.y)
        city_planner.construction_start(t.x, t.y)
        city_planner.construction_update(t.x, t.y)
        city_planner.construction_finalize()
        var bid = city_planner.last_created_building_id()
        city_planner.validate_last_created()
        if (!bid || __building_type(bid) != type) {
            test_planner_exit_build_mode()
            return null
        }
        var b = city.get_building(bid)
        looks.push({ variant: b.variant, orientation: b.orientation })
    }
    test_planner_exit_build_mode()
    return looks
}

function test586_describe(looks) {
    var s = []
    for (var i = 0; i < looks.length; i++) {
        s.push(looks[i].variant + '/' + looks[i].orientation)
    }
    return s.join(' ')
}

function run_test() {
    for (var f = 0; f < TEST586_FLAGS.length; f++) {
        __test586_prev[TEST586_FLAGS[f]] = game_features.get(TEST586_FLAGS[f])
    }
    __log_info_native('[test:586] auto-cycle statue looks')
    if (game_features.default('gameui_auto_cycle_variants')) {
        test586_fail('gameui_auto_cycle_variants must default OFF')
        return
    }

    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)

    game_features.set('gameplay_change_statue_variants', false)
    game_features.set('gameui_auto_cycle_variants', false)
    var off = test586_place_row(BUILDING_SMALL_STATUE, 4)
    if (!off) {
        test586_fail('off: could not place a row of small statues')
        return
    }
    __log_info_native('[test:586] off: ' + test586_describe(off))
    for (var i = 1; i < off.length; i++) {
        if (off[i].variant != off[0].variant || off[i].orientation != off[0].orientation) {
            test586_fail('off: statue ' + i + ' must keep the first look, got ' + test586_describe(off))
            return
        }
    }
    __log_marker('test586_off_same')

    game_features.set('gameui_auto_cycle_variants', true)
    var og = test586_place_row(BUILDING_SMALL_STATUE, 6, { 5: 1 })
    if (!og) {
        test586_fail('og: could not place a row of small statues')
        return
    }
    __log_info_native('[test:586] og: ' + test586_describe(og))
    for (var v = 0; v < 4; v++) {
        if (og[v].variant != v || og[v].orientation != og[0].orientation) {
            test586_fail('og: statue ' + v + ' must take look ' + v + ' with the first facing, got ' + test586_describe(og))
            return
        }
    }
    if (og[4].variant != 0 || og[4].orientation == og[0].orientation) {
        test586_fail('og: the fifth statue must start the next facing at look 0, got ' + test586_describe(og))
        return
    }
    if (og[5].variant != 2 || og[5].orientation != og[4].orientation) {
        test586_fail('og: a rotate press before the sixth statue must skip one look, got ' + test586_describe(og))
        return
    }
    __log_marker('test586_og_cycle')

    game_features.set('gameplay_change_statue_variants', true)
    var count = 5
    var remake = test586_place_row(BUILDING_SMALL_STATUE, count + 1)
    if (!remake) {
        test586_fail('remake: could not place a row of small statues')
        return
    }
    __log_info_native('[test:586] remake: ' + test586_describe(remake))
    for (var k = 1; k < remake.length; k++) {
        if (remake[k].variant != (remake[k - 1].variant + 1) % count) {
            test586_fail('remake: statue ' + k + ' must take the next of ' + count + ' looks, got ' + test586_describe(remake))
            return
        }
    }
    __log_marker('test586_remake_cycle')

    game_features.set('gameplay_change_statue_variants', false)
    var medium = test586_place_row(BUILDING_MEDIUM_STATUE, 2)
    if (!medium || medium[1].variant != (medium[0].variant + 1) % 4) {
        test586_fail('medium statue must cycle too, got ' + (medium ? test586_describe(medium) : 'no row'))
        return
    }
    __log_marker('test586_medium_cycle')

    test586_restore()
    __test586_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test586_ok
        && __test_find_inlog('[test-marker] test586_off_same')
        && __test_find_inlog('[test-marker] test586_og_cycle')
        && __test_find_inlog('[test-marker] test586_remake_cycle')
        && __test_find_inlog('[test-marker] test586_medium_cycle')
}
