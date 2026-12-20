// OG spawn_industry ships 100 output for every 100 input cycle (building_figure.c), and raw sites
// add num_workers progress per day (building_industry.c). gameplay_change_industry_remake_rates
// restores the remake rates: pottery production_rate 40, quarries workers/2, gem mines workers/3.
// Markers:
//   [test-marker] industry_rates_og_ok
//   [test-marker] industry_rates_remake_ok

var __test340_ok = false
var __test340_feat_prev = null

function test340_fail(msg) {
    __log_info_native('[test:340] FAIL: ' + msg)
    if (__test340_feat_prev !== null) {
        game_features.set('gameplay_change_industry_remake_rates', __test340_feat_prev)
    }
    __test_signal_ready()
}

function test340_pottery_output(cx, cy) {
    var bid = __test_building_create(BUILDING_POTTERY_WORKSHOP, cx, cy)
    if (!bid) {
        return -1
    }
    __test_building_force_road_access(bid)
    __test_building_set_houses_covered(bid, 100)
    __test_building_set_workers(bid, 12)
    var b = city.get_building(bid)
    b.consume_resource(RESOURCE_CLAY, -100)
    var i
    for (i = 0; i < 40; i++) {
        __test_city_industry_update_production()
        __test_building_update_day(bid)
    }
    if (__building_industry_progress(bid) != 400 || b.stored_resource(RESOURCE_CLAY) != 100) {
        return -2
    }
    __test_building_spawn_figure(bid)
    var cart = b.get_figure(BUILDING_SLOT_CARTPUSHER)
    if (!cart || b.stored_resource(RESOURCE_CLAY) != 0) {
        return -3
    }
    return __test_figure_carrying_amount(cart.id)
}

function test340_raw_progress(type, x, y, init_deposit) {
    terrain.add({ x: x + 2, y: y }, TERRAIN_ROCK)
    terrain.add({ x: x + 2, y: y + 1 }, TERRAIN_ROCK)
    init_deposit()
    var bid = test_building_place(type, x, y)
    if (!bid) {
        bid = __test_building_create(type, x, y)
    }
    if (!bid) {
        return -1
    }
    __test_building_set_workers(bid, 8)
    city.get_building(bid).houses_covered = 100
    __test_building_update_day(bid)
    __test_city_industry_update_production()
    return __building_industry_progress(bid)
}

function test340_run(remake, expect_pottery, expect_quarry, expect_gems) {
    game_features.set('gameplay_change_industry_remake_rates', remake)
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)
    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    var label = remake ? 'remake' : 'og'

    var pottery = test340_pottery_output(cx, cy)
    if (pottery != expect_pottery) {
        return label + ' pottery from 100 clay want ' + expect_pottery + ' got ' + pottery
    }
    var quarry = test340_raw_progress(BUILDING_STONE_QUARRY, cx + 8, cy, __test_map_quarry_deposits_init)
    if (quarry != expect_quarry) {
        return label + ' stone quarry progress want ' + expect_quarry + ' got ' + quarry
    }
    var gems = test340_raw_progress(BUILDING_GEMSTONE_MINE, cx, cy + 8, __test_map_gems_init)
    if (gems != expect_gems) {
        return label + ' gem mine progress want ' + expect_gems + ' got ' + gems
    }
    return ''
}

function run_test() {
    game_features.set('gameplay_rebalance_workshop_output', false)
    __log_info_native('[test:340] OG workshop output and raw site rates')
    __test340_feat_prev = !!game_features.get('gameplay_change_industry_remake_rates')

    var err = test340_run(false, 100, 8, 8)
    if (err) {
        return test340_fail(err)
    }
    __log_marker('industry_rates_og_ok')

    err = test340_run(true, building_pottery.production_rate, 4, 2)
    if (err) {
        return test340_fail(err)
    }
    __log_marker('industry_rates_remake_ok')

    game_features.set('gameplay_change_industry_remake_rates', __test340_feat_prev)
    __test340_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test340_ok
        && __test_find_inlog('[test-marker] industry_rates_og_ok')
        && __test_find_inlog('[test-marker] industry_rates_remake_ok')
}
