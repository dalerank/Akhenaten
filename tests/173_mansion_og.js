// OG mansion: one across Personal/Family/Dynasty, groundwater need, dynasty 5x5,
// tax_income_or_storage mirrors personal_savings, enemy destroy steals difficulty-%.
// Markers:
//   [test-marker] mansion_og_config_ok
//   [test-marker] mansion_og_unique_ok
//   [test-marker] mansion_og_savings_display_ok
//   [test-marker] mansion_og_governor_spawn_ok
//   [test-marker] mansion_og_enemy_destroy_ok

var ENEMY_THEFT_PCT = [0, 15, 30, 60, 100]

function run_test() {
    __log_info_native('[test:173] mansion OG behavior')
    test_ensure_city_session('data/default.map')

    var personal = city.get_building_params_by_type(BUILDING_PERSONAL_MANSION)
    var family = city.get_building_params_by_type(BUILDING_FAMILY_MANSION)
    var dynasty = city.get_building_params_by_type(BUILDING_DYNASTY_MANSION)
    if (!personal || !family || !dynasty) {
        __log_info_native('[test:173] missing mansion config')
        __test_signal_ready()
        return
    }
    if (!personal.need('groundwater')
        || !family.need('groundwater')
        || !dynasty.need('groundwater')) {
        __log_info_native('[test:173] groundwater need missing')
        __test_signal_ready()
        return
    }
    if ((personal.building_size | 0) !== 3 || (family.building_size | 0) !== 4
        || (dynasty.building_size | 0) !== 5) {
        __log_info_native('[test:173] sizes want 3/4/5 got '
            + personal.building_size + '/' + family.building_size + '/' + dynasty.building_size)
        __test_signal_ready()
        return
    }
    // OG building_properties labor_category -1 (LABOR_CATEGORY_NONE).
    if ((personal.labor_category | 0) !== (LABOR_CATEGORY_NONE | 0)
        || (family.labor_category | 0) !== (LABOR_CATEGORY_NONE | 0)
        || (dynasty.labor_category | 0) !== (LABOR_CATEGORY_NONE | 0)) {
        __log_info_native('[test:173] labor_category want NONE got '
            + personal.labor_category + '/' + family.labor_category + '/' + dynasty.labor_category)
        __test_signal_ready()
        return
    }
    if (typeof building_village_mansion !== 'undefined' && building_village_mansion) {
        __log_info_native('[test:173] remake-only building_village_mansion must be removed')
        __test_signal_ready()
        return
    }
    __log_marker('mansion_og_config_ok')

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0

    // Drop any map-preplaced mansions so share table is a single Personal.
    __test_destroy_buildings_of_type(BUILDING_PERSONAL_MANSION)
    __test_destroy_buildings_of_type(BUILDING_FAMILY_MANSION)
    __test_destroy_buildings_of_type(BUILDING_DYNASTY_MANSION)
    __test_city_buildings_update_tick()
    city.kingdome.personal_savings = 1000

    var mid = __test_building_create(BUILDING_PERSONAL_MANSION, cx, cy)
    if (!mid) {
        __log_info_native('[test:173] create personal mansion failed')
        __test_signal_ready()
        return
    }
    __test_city_buildings_update_tick()
    __test_mansion_update_money_values()

    if (!__das_call('unique_building_built', BUILDING_PERSONAL_MANSION)
        || !__das_call('unique_building_built', BUILDING_FAMILY_MANSION)
        || !__das_call('unique_building_built', BUILDING_DYNASTY_MANSION)) {
        __log_info_native('[test:173] unique across tiers failed after personal placed')
        __test_signal_ready()
        return
    }
    __log_marker('mansion_og_unique_ok')

    var b = city.get_building(mid)
    if ((b.tax_income_or_storage | 0) !== 1000) {
        __log_info_native('[test:173] savings display want 1000 got ' + b.tax_income_or_storage
            + ' (personal_count=' + __city_count_total_buildings(BUILDING_PERSONAL_MANSION) + ')')
        __test_signal_ready()
        return
    }
    __log_marker('mansion_og_savings_display_ok')

    // Remake governor: paced spawn on road access, no labor seekers (OG has none).
    __test_building_force_road_access(mid)
    __test_building_set_figure_spawn_delay(mid, 32)
    var spawned = 0
    for (var s = 0; s < 4; s++) {
        spawned = __test_mansion_spawn_figure(mid) | 0
        if (spawned) {
            break
        }
    }
    if (!spawned) {
        __log_info_native('[test:173] governor spawn failed after paced calls')
        __test_signal_ready()
        return
    }
    __log_marker('mansion_og_governor_spawn_ok')

    var diff = __game_difficulty() | 0
    if (diff < 0 || diff > 4) {
        diff = 2
    }
    var pct = ENEMY_THEFT_PCT[diff]
    var expect_left = 1000 - ((1000 * pct / 100) | 0)
    if (!__test_building_destroy_by_enemy(mid)) {
        __log_info_native('[test:173] destroy_by_enemy failed')
        __test_signal_ready()
        return
    }
    if ((city.kingdome.personal_savings | 0) !== expect_left) {
        __log_info_native('[test:173] after enemy destroy savings want ' + expect_left
            + ' got ' + city.kingdome.personal_savings + ' (diff=' + diff + ' pct=' + pct + ')')
        __test_signal_ready()
        return
    }
    __log_marker('mansion_og_enemy_destroy_ok')
    __test_signal_ready()
}

function check_valid() {
    var markers = [
        'mansion_og_config_ok',
        'mansion_og_unique_ok',
        'mansion_og_savings_display_ok',
        'mansion_og_governor_spawn_ok',
        'mansion_og_enemy_destroy_ok'
    ]
    for (var i = 0; i < markers.length; i++) {
        if (!__test_find_inlog('[test-marker] ' + markers[i])) {
            __log_info_native('[test:173] missing marker: ' + markers[i])
            return false
        }
    }
    return true
}
