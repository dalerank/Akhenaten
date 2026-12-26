// OG lamp maker: Pharaoh_Model row 232, production cycle (100 oil + 100 pottery taken when the
// 100 lamp cart leaves, progress to 400), animation on any oil and any pottery, city sound,
// info window staffing texts and construction_warning_check_lamps.

var __test303_ok = false

var NEEDS_BOTH = '#building_needs_oil_and_pottery'
var NEEDS_OIL = '#building_needs_oil'
var NEEDS_POTTERY = '#building_needs_pottery'
var OIL_OVERSEER = '#import_oil_overseer'
var OIL_ROUTE = '#import_oil_trade_route'
var BUILD_POTTER = '#build_potter'
var POTTERY_OVERSEER = '#import_pottery_overseer'
var POTTERY_ROUTE = '#import_pottery_trade_route'
var SETUP_TRADE = '#setup_trade_route_to_import'
var OVERSEER_IMPORT = '#overseer_of_commerce_to_import'
var ALL_WARNINGS = [NEEDS_BOTH, NEEDS_OIL, NEEDS_POTTERY, OIL_OVERSEER, OIL_ROUTE, BUILD_POTTER,
    POTTERY_OVERSEER, POTTERY_ROUTE, SETUP_TRADE, OVERSEER_IMPORT]

function test303_fail(msg) {
    __log_info_native('[test:303] FAIL: ' + msg)
    __test_signal_ready()
}

function test303_same(field, values) {
    for (var d = 0; d < 5; d++) {
        var expected = values[Math.min(d, values.length - 1)]
        var got = __test_building_dcy(BUILDING_LAMP_WORKSHOP, field, d)
        if (got != expected) {
            test303_fail('model row: ' + field + '[' + d + '] expected ' + expected + ' got ' + got)
            return false
        }
    }
    return true
}

function test303_place() {
    __test_construction_warnings_reset()
    var bid = test_building_place(BUILDING_LAMP_WORKSHOP, -1, -1)
    __test_process_events()
    return bid
}

function test303_shown() {
    var shown = []
    for (var i = 0; i < ALL_WARNINGS.length; i++) {
        if (__test_construction_warning_count(ALL_WARNINGS[i]) > 0) {
            shown.push(ALL_WARNINGS[i])
        }
    }
    return shown.join(',')
}

function test303_expect_warnings(label, expected) {
    if (!test303_place()) {
        test303_fail(label + ': place failed')
        return false
    }
    var shown = test303_shown()
    if (shown != expected.join(',')) {
        test303_fail(label + ': warnings [' + shown + '] expected [' + expected.join(',') + ']')
        return false
    }
    return true
}

function test303_stock_yard(resource) {
    var yard = __test_building_create(BUILDING_STORAGE_YARD, -1, -1)
    return yard && __test_storage_yard_add_resource(yard, resource, 100)
}

function test303_reload() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)
    if (!__scenario_building_allowed(BUILDING_STORAGE_YARD)) {
        __scenario_building_allow(BUILDING_STORAGE_YARD, true)
    }
}

function test303_check_model() {
    if (!test303_same('cost', [20, 80, 100, 120, 150]) || !test303_same('fire_risk', [4, 15, 20, 24, 30])
        || !test303_same('damage_risk', [0]) || !test303_same('laborers', [12])) {
        return false
    }
    if (__building_static_building_size(BUILDING_LAMP_WORKSHOP) != 2
        || __building_static_labor_category(BUILDING_LAMP_WORKSHOP) != LABOR_CATEGORY_INDUSTRY_COMMERCE) {
        test303_fail('size/labor category')
        return false
    }
    __log_marker('test303_model_ok')
    return true
}

function test303_check_warnings() {
    test303_reload()
    var oil_import = city.resources.oil.can_import
    var pottery_import = city.resources.pottery.can_import
    if (oil_import || pottery_import) {
        test303_fail('default.map is expected to have no open oil/pottery route')
        return false
    }

    city.resources.set_produce(RESOURCE_POTTERY, false)
    // Both missing: the oil hint without a route is the overseer text (OG swap).
    if (!test303_expect_warnings('none/no potter', [NEEDS_BOTH, OIL_OVERSEER, POTTERY_OVERSEER])) {
        return false
    }
    city.resources.set_produce(RESOURCE_POTTERY, true)
    if (!test303_expect_warnings('none/potter', [NEEDS_BOTH, OIL_OVERSEER, BUILD_POTTER])) {
        return false
    }
    if (!test303_stock_yard(RESOURCE_POTTERY)) {
        test303_fail('could not stock pottery')
        return false
    }
    if (!test303_expect_warnings('pottery only', [NEEDS_OIL, SETUP_TRADE])) {
        return false
    }
    if (!test303_stock_yard(RESOURCE_OIL)) {
        test303_fail('could not stock oil')
        return false
    }
    if (!test303_expect_warnings('oil and pottery', [])) {
        return false
    }

    test303_reload()
    city.resources.set_produce(RESOURCE_POTTERY, true)
    if (!test303_stock_yard(RESOURCE_OIL) || !test303_expect_warnings('oil only/potter', [NEEDS_POTTERY, BUILD_POTTER])) {
        return false
    }
    city.resources.set_produce(RESOURCE_POTTERY, false)
    if (!test303_expect_warnings('oil only/no potter', [NEEDS_POTTERY, SETUP_TRADE])) {
        return false
    }

    test303_reload()
    if (!test303_stock_yard(RESOURCE_LAMPS) || !test303_expect_warnings('lamps in yards', [])) {
        return false
    }
    __log_marker('test303_warnings_ok')
    return true
}

function test303_stock(bid, resource) {
    return city.get_building(bid).stored_resource(resource)
}

function test303_check_cycle() {
    test303_reload()
    var bid = __test_building_create(BUILDING_LAMP_WORKSHOP, -1, -1)
    if (!bid) {
        test303_fail('create failed')
        return false
    }
    __test_building_force_road_access(bid)
    __test_building_set_houses_covered(bid, 100)
    __test_building_set_workers(bid, 12)
    __test_building_update_day(bid)

    var b = city.get_building(bid)
    b.consume_resource(RESOURCE_OIL, -100)
    __test_city_industry_update_production()
    if (__building_industry_progress(bid) != 0) {
        test303_fail('oil without pottery must hold progress, got ' + __building_industry_progress(bid))
        return false
    }

    b.consume_resource(RESOURCE_POTTERY, -100)
    __test_building_update_day(bid)
    __test_city_industry_update_production()
    if (__building_industry_progress(bid) != 12) {
        test303_fail('one day with 12 workers expected 12 got ' + __building_industry_progress(bid))
        return false
    }

    for (var i = 0; i < 40; i++) {
        __test_city_industry_update_production()
        __test_building_update_day(bid)
    }
    if (__building_industry_progress(bid) != 400 || test303_stock(bid, RESOURCE_OIL) != 100
        || test303_stock(bid, RESOURCE_POTTERY) != 100 || test303_stock(bid, RESOURCE_LAMPS) != 0) {
        test303_fail('done cycle: progress=' + __building_industry_progress(bid) + ' oil=' + test303_stock(bid, RESOURCE_OIL)
            + ' pottery=' + test303_stock(bid, RESOURCE_POTTERY) + ' lamps=' + test303_stock(bid, RESOURCE_LAMPS))
        return false
    }

    __test_building_spawn_figure(bid)
    var cart = city.get_building(bid).get_figure(BUILDING_SLOT_CARTPUSHER)
    if (!cart || !cart.valid) {
        test303_fail('missing cartpusher after the cycle')
        return false
    }
    if (__test_figure_resource(cart.id) != RESOURCE_LAMPS || __test_figure_carrying_amount(cart.id) != 100) {
        test303_fail('expected a 100 lamps cart, got ' + __test_figure_resource(cart.id) + '/' + __test_figure_carrying_amount(cart.id))
        return false
    }
    if (__building_industry_progress(bid) != 0 || test303_stock(bid, RESOURCE_OIL) != 0 || test303_stock(bid, RESOURCE_POTTERY) != 0) {
        test303_fail('cart start must reset progress and take both inputs, progress=' + __building_industry_progress(bid)
            + ' oil=' + test303_stock(bid, RESOURCE_OIL) + ' pottery=' + test303_stock(bid, RESOURCE_POTTERY))
        return false
    }
    __log_marker('test303_cycle_ok')

    b = city.get_building(bid)
    b.consume_resource(RESOURCE_OIL, -50)
    b.consume_resource(RESOURCE_POTTERY, -50)
    __test_building_update_day(bid)
    if (!city.get_building(bid).play_animation) {
        test303_fail('any oil and any pottery must animate')
        return false
    }
    b.consume_resource(RESOURCE_POTTERY, 50)
    __test_building_update_day(bid)
    if (city.get_building(bid).play_animation) {
        test303_fail('no pottery must stop the animation')
        return false
    }
    __log_marker('test303_animation_ok')

    if (__test_sound_city_mark_building(bid, 4) != __test_sound_city_channel("lamp_workshop")) {
        test303_fail('sound channel')
        return false
    }
    __log_marker('test303_sound_ok')
    return true
}

function test303_check_staff_texts() {
    test303_reload()
    var bid = __test_building_create(BUILDING_LAMP_WORKSHOP, -1, -1)
    var b = city.get_building(bid)
    __test_building_force_road_access(bid)
    b.consume_resource(RESOURCE_OIL, -100)
    b.consume_resource(RESOURCE_POTTERY, -100)
    var workers = [12, 9, 8, 6, 5, 3, 2, 1]
    var want = [6, 7, 8, 8, 9, 9, 10, 10]
    for (var i = 0; i < workers.length; i++) {
        __test_building_set_workers(bid, workers[i])
        __test_show_tile_info(bid)
        __test_pump_frames(3)
        var got = __test_info_ui_text('warning_text')
        window_go_back()
        __test_pump_frames(2)
        if (got != __loc(b.meta_text_id, want[i])) {
            test303_fail('staff text for ' + workers[i] + ' workers = "' + got + '" expected ' + want[i])
            return false
        }
    }
    __log_marker('test303_staff_texts_ok')
    return true
}

function run_test() {
    __log_info_native('[test:303] lamp workshop OG')
    if (!test303_check_model() || !test303_check_warnings() || !test303_check_cycle() || !test303_check_staff_texts()) {
        return
    }
    __test303_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test303_ok
        && __test_find_inlog('[test-marker] test303_model_ok')
        && __test_find_inlog('[test-marker] test303_warnings_ok')
        && __test_find_inlog('[test-marker] test303_cycle_ok')
        && __test_find_inlog('[test-marker] test303_animation_ok')
        && __test_find_inlog('[test-marker] test303_sound_ok')
        && __test_find_inlog('[test-marker] test303_staff_texts_ok')
}
