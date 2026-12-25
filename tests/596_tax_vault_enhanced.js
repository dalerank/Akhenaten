// Enhanced tax collection (gameplay_change_new_tax_collection_system): a house's monthly tax goes only to the
// tax collector that visited it; a stale or foreign collector id credits nobody, and the collector's vault
// saturates instead of wrapping.
// Markers:
//   [test-marker] tax_vault_foreign_id_ok
//   [test-marker] tax_vault_collector_ok
//   [test-marker] tax_vault_saturates_ok

var feature0 = false

function finish() {
    game_features.set('gameplay_change_new_tax_collection_system', feature0)
    __test_signal_ready()
}

function collect_for(hid, collector_id) {
    __test_house_set_tax_visit(hid, collector_id)
    __city_finance_collect_monthly_taxes()
}

function run_test() {
    __log_info_native('[test:596] Enhanced tax collector vault')
    test_ensure_city_session('data/default.map')
    feature0 = !!game_features.gameplay_change_new_tax_collection_system
    game_features.set('gameplay_change_new_tax_collection_system', true)

    var hid = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, -1, -1)
    var pop = hid ? __test_house_set_population(hid, 370) : 0
    var tid = __test_building_create(BUILDING_TAX_COLLECTOR, -1, -1)
    var wid = __test_building_create(BUILDING_WELL, -1, -1)
    if (!hid || pop < 1 || !tid || !wid) {
        __log_info_native('[test:596] setup failed hid=' + hid + ' pop=' + pop + ' tid=' + tid + ' wid=' + wid)
        finish()
        return
    }

    __city_taxes.tax_percentage = 7
    var collector = city.get_building(tid)
    var well = city.get_building(wid)

    collect_for(hid, wid)
    var well_vault = well.deben_storage | 0
    var collector_vault = collector.deben_storage | 0
    __log_info_native('[test:596] foreign id: well=' + well_vault + ' collector=' + collector_vault)
    if (well_vault !== 0 || collector_vault !== 0) {
        finish()
        return
    }
    __log_marker('tax_vault_foreign_id_ok')

    collect_for(hid, tid)
    var credited = collector.deben_storage | 0
    __log_info_native('[test:596] own collector credited ' + credited + ', house id after ' + __test_house_tax_collector_id(hid))
    if (credited <= 0 || __test_house_tax_collector_id(hid) !== 0) {
        finish()
        return
    }
    __log_marker('tax_vault_collector_ok')

    collector.deben_storage = 65535 - 1
    collect_for(hid, tid)
    var full = collector.deben_storage | 0
    __log_info_native('[test:596] near-full vault after collection ' + full)
    if (full !== 65535) {
        finish()
        return
    }
    __log_marker('tax_vault_saturates_ok')
    finish()
}

function check_valid() {
    return __test_find_inlog('[test-marker] tax_vault_foreign_id_ok')
        && __test_find_inlog('[test-marker] tax_vault_collector_ok')
        && __test_find_inlog('[test-marker] tax_vault_saturates_ok')
}
