// The sidebar asks the build menu which of its categories have items in every draw, and a script draw runs in the
// frame arena: an object made there and kept in a global ("ephemeral object escaped to heap") aborted the game.
// Markers:
//   [test-marker] building_menu_cache_in_draw_ok

function run_test() {
    __log_info_native('[test:291] building menu counted from the sidebar draw')
    test_reload_city_session('data/default.map')
    __test_pump_frames(2)

    emit event_building_menu_update{ stage: "enable_all" }
    __test_draw_frames(3)

    var items = __das_call('build_menu_count', BUILDING_MENU_HEALTH)
    if (items > 0 && !__test_find_inlog('ephemeral object escaped')) {
        __log_marker('building_menu_cache_in_draw_ok')
    } else {
        __log_info_native('[test:291] FAIL: health items=' + items)
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('building_menu_cache_in_draw_ok')
}
