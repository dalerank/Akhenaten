// BB0–BB3: multi-buyer bazaar — slots, complementary, fallback, demand, OFF slot1.
// Markers:
//   [test-marker] bazaar_multi_flag_off_ok
//   [test-marker] bazaar_multi_slot_const_ok
//   [test-marker] bazaar_multi_max_buyers_ok
//   [test-marker] bazaar_multi_slot3_alive_ok
//   [test-marker] bazaar_multi_slot2_poof_ok
//   [test-marker] bazaar_multi_count_ok
//   [test-marker] bazaar_multi_finished_not_counted_ok
//   [test-marker] bazaar_multi_cooldown_last_ok
//   [test-marker] bazaar_multi_reclaim_ok
//   [test-marker] bazaar_multi_exclude_ok
//   [test-marker] bazaar_multi_complementary_ok
//   [test-marker] bazaar_multi_pottery_beats_food2_ok
//   [test-marker] bazaar_multi_fallback_food2_ok
//   [test-marker] bazaar_multi_demand_no_burn_on_fail_ok
//   [test-marker] bazaar_multi_demand_freeze_ok
//   [test-marker] bazaar_multi_off_slot1_ok   (OFF = OG dual food+goods)
//   [test-marker] bazaar_multi_off_clears_slot3_ok

var __test488_ok = {
    flag: false,
    slot: false,
    maxb: false,
    slot3: false,
    slot2: false,
    count: false,
    finished: false,
    cooldown: false,
    reclaim: false,
    exclude: false,
    complementary: false,
    beats: false,
    fallback: false,
    demand_fail: false,
    demand: false,
    offslot: false,
    offclear: false
}

// #644: a granary is reached through its perimeter road tiles, so faking road_network_id is not
// enough -- lay a real road along one side of the footprint and take the network the map computes.
function grant_granary_road(bid) {
    var b = city.get_building(bid)
    var t = __building_tile(bid)
    var dx
    for (dx = -1; dx <= b.size; dx++) {
        terrain.add({ x: t.x + dx, y: t.y - 1 }, TERRAIN_ROAD)
    }
    __test_update_road_network()
    b.has_road_access = true
    return __test_tile_road_network(__test_grid_offset_xy(t.x, t.y - 1))
}

function run_test() {
    game_features.set('gameplay_enhanced_food_mill', false)
    __log_info_native('[test:488] bazaar multi buyers')
    test_ensure_city_session('data/default.map')

    var flag_prev = game_features.get('gameplay_change_bazaar_multi_buyers')
    var flag_default = game_features.default('gameplay_change_bazaar_multi_buyers')
    if (flag_default) {
        __log_info_native('[test:488] flag default should be OFF')
        __test_signal_ready()
        return
    }
    __log_marker('bazaar_multi_flag_off_ok')
    __test488_ok.flag = true

    // Pin foods for --no-resource / empty empire maps.
    __test_set_allowed_food(0, RESOURCE_GRAIN)
    __test_set_allowed_food(1, RESOURCE_FIGS)

    game_features.set('gameplay_change_bazaar_multi_buyers', false)

    function finish() {
        game_features.set('gameplay_change_bazaar_multi_buyers', flag_prev)
        __test_signal_ready()
    }

    if (typeof BUILDING_SLOT_MARKET_BUYER_2 === 'undefined' || BUILDING_SLOT_MARKET_BUYER_2 != 3) {
        __log_info_native('[test:488] MARKET_BUYER_2 want 3 got ' + BUILDING_SLOT_MARKET_BUYER_2)
        finish()
        return
    }
    if (BUILDING_SLOT_MARKET_BUYER != 1 || BUILDING_SLOT_LABOR_SEEKER != 2) {
        __log_info_native('[test:488] slot layout broken')
        finish()
        return
    }
    __log_marker('bazaar_multi_slot_const_ok')
    __test488_ok.slot = true

    var max_buyers = __test_bazaar_max_buyers_param()
    if (max_buyers != 2) {
        __log_info_native('[test:488] max_buyers want 2 got ' + max_buyers)
        finish()
        return
    }
    __log_marker('bazaar_multi_max_buyers_ok')
    __test488_ok.maxb = true

    var bid = __test_building_create(BUILDING_BAZAAR, -1, -1)
    if (!bid) {
        __log_info_native('[test:488] bazaar create failed')
        finish()
        return
    }

    var fid3 = __test_bazaar_attach_buyer(bid, BUILDING_SLOT_MARKET_BUYER_2, 0)
    if (!fid3) {
        __log_info_native('[test:488] buyer on slot 3 poofed or missing')
        finish()
        return
    }
    __log_marker('bazaar_multi_slot3_alive_ok')
    __test488_ok.slot3 = true

    var fid2 = __test_bazaar_attach_buyer(bid, BUILDING_SLOT_LABOR_SEEKER, 4)
    if (fid2) {
        __log_info_native('[test:488] buyer on slot 2 should poof')
        finish()
        return
    }
    __log_marker('bazaar_multi_slot2_poof_ok')
    __test488_ok.slot2 = true

    var n = __test_bazaar_count_buyers(bid)
    if (n != 1) {
        __log_info_native('[test:488] count want 1 got ' + n)
        finish()
        return
    }
    __log_marker('bazaar_multi_count_ok')
    __test488_ok.count = true

    __test_figure_set_action(fid3, -1)
    n = __test_bazaar_count_buyers(bid)
    if (n != 0) {
        __log_info_native('[test:488] finished buyer still counted: ' + n)
        finish()
        return
    }
    __log_marker('bazaar_multi_finished_not_counted_ok')
    __test488_ok.finished = true

    var left = __test_bazaar_reclaim_slot(bid, BUILDING_SLOT_MARKET_BUYER_2)
    if (left != 0) {
        __log_info_native('[test:488] reclaim left figure id ' + left)
        finish()
        return
    }
    __log_marker('bazaar_multi_reclaim_ok')
    __test488_ok.reclaim = true

    game_features.set('gameplay_change_bazaar_multi_buyers', true)
    var fid_a = __test_bazaar_attach_buyer(bid, BUILDING_SLOT_MARKET_BUYER, 0)
    var fid_b = __test_bazaar_attach_buyer(bid, BUILDING_SLOT_MARKET_BUYER_2, 4)
    if (!fid_a || !fid_b) {
        __log_info_native('[test:488] dual attach failed a=' + fid_a + ' b=' + fid_b)
        finish()
        return
    }
    __test_figure_set_action(fid_a, -1)
    var delay = __test_bazaar_on_buyer_returned(fid_b)
    if (delay != -3) {
        __log_info_native('[test:488] cooldown want -3 got ' + delay)
        finish()
        return
    }
    __log_marker('bazaar_multi_cooldown_last_ok')
    __test488_ok.cooldown = true

    __test_figure_set_action(fid_a, 145)
    if (__test_bazaar_busy_excludes(bid, 0) != 1) {
        __log_info_native('[test:488] food0 should be excluded')
        finish()
        return
    }
    if (__test_bazaar_busy_excludes(bid, 4) != 1) {
        __log_info_native('[test:488] good0 should be excluded')
        finish()
        return
    }
    __log_marker('bazaar_multi_exclude_ok')
    __test488_ok.exclude = true

    // --- Complementary + granary setup ---
    __test_figure_set_action(fid_b, -1)
    __test_bazaar_reclaim_slot(bid, BUILDING_SLOT_MARKET_BUYER_2)
    __test_figure_set_action(fid_a, 145)
    if (__test_bazaar_count_buyers(bid) != 1) {
        __log_info_native('[test:488] want one food buyer, got ' + __test_bazaar_count_buyers(bid))
        finish()
        return
    }

    var sy = __test_building_create(BUILDING_STORAGE_YARD, -1, -1)
    var granary = __test_building_create(BUILDING_GRANARY, -1, -1)
    if (!sy || !granary) {
        __log_info_native('[test:488] sy/granary create failed')
        finish()
        return
    }
    city.get_building(bid).road_network_id = grant_granary_road(granary)
    if (!__test_bazaar_link_storage(bid, sy) || !__test_bazaar_link_storage(bid, granary)) {
        __log_info_native('[test:488] link storage failed')
        finish()
        return
    }
    if (!__test_storage_yard_add_resource(sy, RESOURCE_POTTERY, 400)) {
        __log_info_native('[test:488] pottery stock failed')
        finish()
        return
    }
    if (!__test_granary_add_allowed_food(granary, 1, 400)) {
        __log_info_native('[test:488] food1 stock failed (allowed_foods[1] missing?)')
        finish()
        return
    }
    __test_bazaar_set_good_demands(bid, 10, 0, 0, 0)

    // food1+food2 available + pottery → complementary pottery (not food2)
    var inv = __test_bazaar_pick_next_inventory(bid)
    if (inv != 4) {
        __log_info_native('[test:488] complementary want pottery(4) got ' + inv)
        finish()
        return
    }
    __log_marker('bazaar_multi_complementary_ok')
    __test488_ok.complementary = true

    inv = __test_bazaar_pick_next_inventory(bid)
    if (inv != 4) {
        __log_info_native('[test:488] pottery must beat food2, got ' + inv)
        finish()
        return
    }
    __log_marker('bazaar_multi_pottery_beats_food2_ok')
    __test488_ok.beats = true

    // Fallback: goods gated (demand 0) → foods-only → food2 (index 1)
    __test_bazaar_set_good_demands(bid, 0, 0, 0, 0)
    inv = __test_bazaar_pick_next_inventory(bid)
    if (inv != 1) {
        __log_info_native('[test:488] fallback want food2(1) got ' + inv)
        finish()
        return
    }
    __log_marker('bazaar_multi_fallback_food2_ok')
    __test488_ok.fallback = true

    // Failed complementary must not burn demand (goods probe fails → food fallback).
    if (!__test_storage_yard_remove_resource(sy, RESOURCE_POTTERY, 9999)) {
        __log_info_native('[test:488] remove pottery failed')
        finish()
        return
    }
    __test_bazaar_set_good_demands(bid, 5, 0, 0, 0)
    inv = __test_bazaar_pick_next_inventory(bid)
    if (inv != 1) {
        __log_info_native('[test:488] fail-complementary fallback want food2(1) got ' + inv)
        finish()
        return
    }
    if (__test_bazaar_pottery_demand(bid) != 5) {
        __log_info_native('[test:488] demand must stay 5 after failed goods probe, got '
            + __test_bazaar_pottery_demand(bid))
        finish()
        return
    }
    __log_marker('bazaar_multi_demand_no_burn_on_fail_ok')
    __test488_ok.demand_fail = true

    // Demand freeze while buyer out; tick when none out.
    if (!__test_storage_yard_add_resource(sy, RESOURCE_POTTERY, 400)) {
        __log_info_native('[test:488] restore pottery failed')
        finish()
        return
    }
    __test_bazaar_set_good_demands(bid, 5, 0, 0, 0)
    __test_bazaar_pick_next_inventory(bid) // buyer still out → no tick
    if (__test_bazaar_pottery_demand(bid) != 5) {
        __log_info_native('[test:488] demand freeze want 5 got ' + __test_bazaar_pottery_demand(bid))
        finish()
        return
    }
    __test_figure_set_action(fid_a, -1)
    __test_bazaar_reclaim_slot(bid, BUILDING_SLOT_MARKET_BUYER)
    if (__test_bazaar_count_buyers(bid) != 0) {
        __log_info_native('[test:488] expected 0 buyers before demand tick')
        finish()
        return
    }
    __test_bazaar_set_good_demands(bid, 5, 0, 0, 0)
    __test_bazaar_pick_next_inventory(bid)
    if (__test_bazaar_pottery_demand(bid) != 4) {
        __log_info_native('[test:488] demand tick want 4 got ' + __test_bazaar_pottery_demand(bid))
        finish()
        return
    }
    __log_marker('bazaar_multi_demand_freeze_ok')
    __test488_ok.demand = true

    // OFF path = OG: food buyer on slot 1, goods buyer on slot 3 (when demand + stock).
    game_features.set('gameplay_change_bazaar_multi_buyers', false)
    __test_bazaar_reclaim_slot(bid, BUILDING_SLOT_MARKET_BUYER)
    __test_bazaar_reclaim_slot(bid, BUILDING_SLOT_MARKET_BUYER_2)
    __test_bazaar_set_inventory(bid, 0, 0)
    __test_bazaar_set_inventory(bid, 4, 0)
    __test_bazaar_set_good_demands(bid, 10, 0, 0, 0)
    if (!__test_bazaar_force_spawn(bid)) {
        __log_info_native('[test:488] force spawn failed')
        finish()
        return
    }
    var s1 = __test_bazaar_slot_figure(bid, BUILDING_SLOT_MARKET_BUYER)
    var s3 = __test_bazaar_slot_figure(bid, BUILDING_SLOT_MARKET_BUYER_2)
    if (!s1) {
        __log_info_native('[test:488] OFF/OG spawn should fill food slot 1')
        finish()
        return
    }
    if (!s3) {
        __log_info_native('[test:488] OFF/OG spawn should fill goods slot 3')
        finish()
        return
    }
    if (!__test_market_buyer_og_is_food_trip(s1)) {
        __log_info_native('[test:488] slot1 should be food trip')
        finish()
        return
    }
    if (__test_market_buyer_og_is_food_trip(s3) != 0) {
        __log_info_native('[test:488] slot3 should be goods trip')
        finish()
        return
    }
    __log_marker('bazaar_multi_off_slot1_ok')
    __test488_ok.offslot = true

    // OFF/OG reclaims a dead leftover on slot 3 then can refill goods.
    __test_figure_set_action(s3, -1)
    __test_bazaar_reclaim_slot(bid, BUILDING_SLOT_MARKET_BUYER_2)
    if (__test_bazaar_slot_figure(bid, BUILDING_SLOT_MARKET_BUYER_2)) {
        __log_info_native('[test:488] reclaim should clear dead goods buyer')
        finish()
        return
    }
    __test_bazaar_set_good_demands(bid, 10, 0, 0, 0)
    __test_bazaar_force_spawn(bid)
    s3 = __test_bazaar_slot_figure(bid, BUILDING_SLOT_MARKET_BUYER_2)
    if (!s3) {
        __log_info_native('[test:488] OFF/OG should respawn goods buyer on slot 3')
        finish()
        return
    }
    __log_marker('bazaar_multi_off_clears_slot3_ok')
    __test488_ok.offclear = true

    finish()
}

function check_valid() {
    if (!__test488_ok.flag || !__test488_ok.slot || !__test488_ok.maxb
        || !__test488_ok.slot3 || !__test488_ok.slot2 || !__test488_ok.count
        || !__test488_ok.finished || !__test488_ok.cooldown
        || !__test488_ok.reclaim || !__test488_ok.exclude || !__test488_ok.complementary
        || !__test488_ok.beats || !__test488_ok.fallback || !__test488_ok.demand_fail
        || !__test488_ok.demand || !__test488_ok.offslot || !__test488_ok.offclear) {
        __log_info_native('[test:488] one or more phases failed')
        return false
    }

    var markers = [
        'bazaar_multi_flag_off_ok',
        'bazaar_multi_slot_const_ok',
        'bazaar_multi_max_buyers_ok',
        'bazaar_multi_slot3_alive_ok',
        'bazaar_multi_slot2_poof_ok',
        'bazaar_multi_count_ok',
        'bazaar_multi_finished_not_counted_ok',
        'bazaar_multi_cooldown_last_ok',
        'bazaar_multi_reclaim_ok',
        'bazaar_multi_exclude_ok',
        'bazaar_multi_complementary_ok',
        'bazaar_multi_pottery_beats_food2_ok',
        'bazaar_multi_fallback_food2_ok',
        'bazaar_multi_demand_no_burn_on_fail_ok',
        'bazaar_multi_demand_freeze_ok',
        'bazaar_multi_off_slot1_ok',
        'bazaar_multi_off_clears_slot3_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        var marker = '[test-marker] ' + markers[i]
        if (!__test_find_inlog(marker)) {
            __log_info_native('[test:488] missing marker: ' + marker)
            return false
        }
    }
    return true
}
