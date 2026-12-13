function library_cap_serve(feature, fid, house) {
    game_features.set('gameplay_change_library_service_cap', feature)
    city.get_house(house).library = 0
    var served = __test_figure_provide_service(fid)
    return { served: served, library: city.get_house(house).library }
}

function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)
    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0

    var library = __test_building_create(BUILDING_LIBRARY, cx + 10, cy + 10)
    var house = __test_building_create(BUILDING_HOUSE_CRUDE_HUT, cx, cy)
    if (!library || !house || __test_house_set_population(house, 10) < 1) {
        __log_info_native('[test:library_service_cap] setup failed library=' + library + ' house=' + house)
        __test_signal_ready()
        return
    }
    var fid = test_figure_create(FIGURE_LIBRARIAN, cx, cy + 1)
    __test_figure_set_home(fid, library)

    var og = library_cap_serve(false, fid, house)
    var enhanced = library_cap_serve(true, fid, house)
    __log_info_native('[test:library_service_cap] house without road: og served=' + og.served + ' library=' + og.library
        + ' enhanced served=' + enhanced.served + ' library=' + enhanced.library)

    if (og.served == 1 && og.library > 0) {
        __log_marker('library_service_cap_og_serves_any_house_ok')
    }
    if (enhanced.served == 0 && enhanced.library == 0) {
        __log_marker('library_service_cap_needs_road_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] library_service_cap_og_serves_any_house_ok')
        && __test_find_inlog('[test-marker] library_service_cap_needs_road_ok')
}
