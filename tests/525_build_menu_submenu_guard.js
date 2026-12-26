// Build-menu submenu groups (BUILDING_MENU_*) must never arm the build planner,
// and an empty submenu must not be offered as a menu entry.
// Regression: in a city whose scenario lists the Farms menu group as allowed
// but none of the farm crops, selecting "Farms" armed the planner with
// BUILDING_MENU_FARMS; the next map click hit
// `verify_no_crash(params.building_size > 0)` and left the UI stuck
// ("No building model registered for type 2").
// Enabling a building opens its menu category, whether its config is written in JS or in das.

function menu_category_opens(type, category) {
    emit event_building_menu_update{ stage: 'disable_all' }
    emit event_use_building{ type: type, en: true }
    __test_process_events()
    return __das_call('build_menu_count', category) == 1 && __das_call('build_menu_enabled', category)
}

function check_menu_categories() {
    var cases = [
        { hint: 'temple',          type: BUILDING_TEMPLE_RA,         category: BUILDING_MENU_TEMPLES }
        { hint: 'shrine',          type: BUILDING_SHRINE_RA,         category: BUILDING_MENU_SHRINES }
        { hint: 'clay pit',        type: BUILDING_CLAY_PIT,          category: BUILDING_MENU_RAW_MATERIALS }
        { hint: 'gold mine',       type: BUILDING_GOLD_MINE,         category: BUILDING_MENU_RAW_MATERIALS }
        { hint: 'stone quarry',    type: BUILDING_STONE_QUARRY,      category: BUILDING_MENU_RAW_MATERIALS }
        { hint: 'wood cutter',     type: BUILDING_WOOD_CUTTERS,      category: BUILDING_MENU_RAW_MATERIALS }
        { hint: 'pottery',         type: BUILDING_POTTERY_WORKSHOP,  category: BUILDING_MENU_INDUSTRY }
        { hint: 'barley farm',     type: BUILDING_BARLEY_FARM,       category: BUILDING_MENU_FARMS }
        { hint: 'carpenter guild', type: BUILDING_CARPENTERS_GUILD,  category: BUILDING_MENU_CONSTURCTION_GUILDS }
    ]
    var failed = 0
    for (var i = 0; i < cases.length; i++) {
        if (!menu_category_opens(cases[i].type, cases[i].category)) {
            __log_info_native('[test:menu_submenu_guard] FAIL: ' + cases[i].hint + ' does not open its category')
            failed++
        }
    }
    __log_marker('menu_submenu_guard:closed_categories=' + failed)
}

function check_workshop_advisors() {
    var weaponsmith = city.get_building_params_by_type(BUILDING_WEAPONSMITH)
    var ok = weaponsmith.info_advisor(0) == ADVISOR_LABOR && weaponsmith.info_advisor(1) == ADVISOR_MILITARY
        && weaponsmith.info_advisor(2) == ADVISOR_NONE
    __log_marker('menu_submenu_guard:workshop_advisors=' + (ok ? 1 : 0))
}

function run_test() {
    game_features.set('gameplay_enhanced_flood_basins', false)
    test_reload_city_session('data/default.map')
    __test_process_events()

    // Reproduce the scenario state of a map that lists menu-group ids in its
    // allowed buildings: the FARMS menu group allowed, but no farm crops, and
    // exactly one real food building (WORK_CAMP) available.
    for (var i = 0; i < BUILDING_MAX; i++) {
        __scenario_building_allow(i, false)
    }
    __scenario_building_allow(BUILDING_MENU_FARMS, true)
    __scenario_building_allow(BUILDING_WORK_CAMP, true)
    emit event_building_menu_update{ stage: 'stage_normal' }
    __test_process_events()

    // The empty Farms submenu must not be reported as a menu entry.
    __log_marker('menu_submenu_guard:count_items_farms=' + __das_call('build_menu_count', BUILDING_MENU_FARMS))
    __log_marker('menu_submenu_guard:count_items_food=' + __das_call('build_menu_count', BUILDING_MENU_FOOD))
    __log_marker('menu_submenu_guard:work_camp_enabled=' + __das_call('build_menu_enabled', BUILDING_WORK_CAMP))

    // Clicking the submenu entry switches the menu but leaves the planner unarmed.
    __das_call('open_build_menu', BUILDING_MENU_FOOD)
    __test_pump_frames(2)
    __das_call('choose_menu_item', BUILDING_MENU_FARMS)
    __test_process_events()
    __log_marker('menu_submenu_guard:planner_after_submenu_click=' + city_planner.build_type)

    // A direct event for a menu group must also be a no-op.
    emit event_city_building_mode{ value: BUILDING_MENU_FARMS }
    __test_process_events()
    __log_marker('menu_submenu_guard:planner_after_direct_event=' + city_planner.build_type)

    // Real buildings still arm and place.
    var bid = test_building_place(BUILDING_WORK_CAMP, -1, -1)
    __log_marker('menu_submenu_guard:work_camp_placed=' + (bid ? 1 : 0))

    check_menu_categories()
    check_workshop_advisors()
    __test_signal_ready()
}

function check_valid() {
    if (__test_find_inlog('menu_submenu_guard:planner_after_submenu_click=0')
        && __test_find_inlog('menu_submenu_guard:planner_after_direct_event=0')
        && __test_find_inlog('menu_submenu_guard:work_camp_placed=1')
        && __test_find_inlog('menu_submenu_guard:count_items_farms=0')
        && __test_find_inlog('menu_submenu_guard:closed_categories=0')
        && __test_find_inlog('menu_submenu_guard:workshop_advisors=1')
        && __test_find_inlog('menu_submenu_guard:count_items_food=1')
        && __test_find_inlog('menu_submenu_guard:work_camp_enabled=true')) {
        return true
    }
    __log_info_native('[test:menu_submenu_guard] guard conditions not met')
    return false
}
