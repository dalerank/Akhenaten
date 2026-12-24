// Library OG spawn_stock_walker: days between librarians from {5,10,25,50,100} by worker %,
// papyrus (walker_cost by difficulty) paid only when the librarian leaves; no papyrus => no librarian,
// while the day counter keeps running. Model cost/fire/damage match Pharaoh_Model_*.txt.

var __test141_ok = false

function test141_fail(msg) {
    __log_info_native('[test:141] FAIL: ' + msg)
    __test_signal_ready()
}

function test141_spawn(bid) {
    __test_building_call(bid, 'spawn_figure')
    return __test_count_figures(FIGURE_LIBRARIAN)
}

function test141_walker_cost(bid) {
    __test_building_set_figure_slot(bid, BUILDING_SLOT_SERVICE, 0)
    var b = city.get_building(bid)
    b.figure_spawn_delay = 100
    b.consume_resource(RESOURCE_PAPYRUS, -100)
    var stored = b.stored_resource(RESOURCE_PAPYRUS)
    __test_building_call(bid, 'spawn_figure')
    return stored - city.get_building(bid).stored_resource(RESOURCE_PAPYRUS)
}

function run_test() {
    __log_info_native('[test:141] library OG librarian spawn')
    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)

    var bid = test_building_place(BUILDING_LIBRARY, -1, -1)
    if (!bid) {
        test141_fail('place failed')
        return
    }

    var zt = __building_tile(bid)
    for (var dx = 0; dx < 4; dx++) {
        terrain.add({ x: zt.x + dx, y: zt.y + 3 }, TERRAIN_ROAD)
    }
    __test_update_road_network()
    __test_check_kingdome_access()

    __test_building_set_workers(bid, 30)
    var b = city.get_building(bid)
    b.has_road_access = true
    b.figure_spawn_delay = 0
    city.figures.remove_figures(FIGURE_LIBRARIAN)

    var cost = dcy_get([5, 10, 20, 40, 60])

    for (var i = 0; i < 10; i++) {
        if (test141_spawn(bid) > 0) {
            test141_fail('librarian spawned without papyrus at day ' + i)
            return
        }
    }
    b = city.get_building(bid)
    if (b.figure_spawn_delay != 10) {
        test141_fail('day counter must keep running without stock, got ' + b.figure_spawn_delay)
        return
    }
    __log_marker('test141_no_papyrus_no_librarian')

    b.consume_resource(RESOURCE_PAPYRUS, -(cost * 2))
    if (test141_spawn(bid) < 1) {
        test141_fail('expected librarian once papyrus stocked, cost=' + cost)
        return
    }
    b = city.get_building(bid)
    if (b.stored_resource(RESOURCE_PAPYRUS) != cost) {
        test141_fail('papyrus after spawn expected ' + cost + ' got ' + b.stored_resource(RESOURCE_PAPYRUS))
        return
    }
    if (b.figure_spawn_delay != 0) {
        test141_fail('day counter must reset after spawn, got ' + b.figure_spawn_delay)
        return
    }
    __log_marker('test141_paid_on_spawn:' + cost)

    // 100% workers: OG delay 5 => 6th day spawns. Fresh library: a poofed librarian keeps its slot until cleanup.
    var bid2 = test_building_place(BUILDING_LIBRARY, -1, -1)
    if (!bid2) {
        test141_fail('second place failed')
        return
    }
    var zt2 = __building_tile(bid2)
    for (var dx2 = 0; dx2 < 4; dx2++) {
        terrain.add({ x: zt2.x + dx2, y: zt2.y + 3 }, TERRAIN_ROAD)
    }
    __test_update_road_network()
    __test_building_set_workers(bid2, 30)
    var b2 = city.get_building(bid2)
    b2.has_road_access = true
    b2.figure_spawn_delay = 0
    b2.consume_resource(RESOURCE_PAPYRUS, -cost)

    var librarians = __test_count_figures(FIGURE_LIBRARIAN)
    for (var d = 1; d <= 5; d++) {
        if (test141_spawn(bid2) > librarians) {
            test141_fail('librarian spawned too early at day ' + d)
            return
        }
    }
    if (test141_spawn(bid2) <= librarians) {
        test141_fail('librarian expected on day 6 at 100% workers')
        return
    }
    __log_marker('test141_delay_100pct')

    var cid = test_building_place(BUILDING_TEMPLE_COMPLEX_PTAH, -1, -1)
    var complex = city.get_temple_complex()
    if (!cid || !complex || complex.type != BUILDING_TEMPLE_COMPLEX_PTAH) {
        test141_fail('ptah complex place failed id=' + cid)
        return
    }
    if (test141_walker_cost(bid2) != cost) {
        test141_fail('discount applied without oracle')
        return
    }
    complex.temple_complex_upgrades = TEMPLE_COMPLEX_UPGRADE_ORACLE
    var discounted = Math.floor(cost * dcy_get([12, 60, 60, 70, 90]) / 100)
    var paid = test141_walker_cost(bid2)
    if (paid != discounted) {
        test141_fail('ptah oracle cost expected ' + discounted + ' got ' + paid)
        return
    }
    __log_marker('test141_ptah_oracle_cost:' + discounted)

    var expected_cost = [90, 360, 450, 540, 675]
    var expected_fire = [6, 25, 30, 36, 45]
    var expected_damage = [1, 3, 5, 6, 7]
    for (var d = 0; d < 5; d++) {
        if (__test_building_dcy(BUILDING_LIBRARY, 'cost', d) != expected_cost[d]) {
            test141_fail('cost[' + d + '] expected ' + expected_cost[d] + ' got ' + __test_building_dcy(BUILDING_LIBRARY, 'cost', d))
            return
        }
        if (__test_building_dcy(BUILDING_LIBRARY, 'fire_risk', d) != expected_fire[d]) {
            test141_fail('fire_risk[' + d + '] expected ' + expected_fire[d] + ' got ' + __test_building_dcy(BUILDING_LIBRARY, 'fire_risk', d))
            return
        }
        if (__test_building_dcy(BUILDING_LIBRARY, 'damage_risk', d) != expected_damage[d]) {
            test141_fail('damage_risk[' + d + '] expected ' + expected_damage[d] + ' got ' + __test_building_dcy(BUILDING_LIBRARY, 'damage_risk', d))
            return
        }
    }
    __log_marker('test141_og_model')

    __test141_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test141_ok
        && __test_find_inlog('[test-marker] test141_no_papyrus_no_librarian')
        && __test_find_inlog('[test-marker] test141_paid_on_spawn:')
        && __test_find_inlog('[test-marker] test141_delay_100pct')
        && __test_find_inlog('[test-marker] test141_ptah_oracle_cost:')
        && __test_find_inlog('[test-marker] test141_og_model')
}
