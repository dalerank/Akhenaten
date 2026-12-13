function warehouses_place_yard(feature) {
    game_features.set('gameplay_change_warehouses_dont_accept', feature)
    var bid = test_building_place(BUILDING_STORAGE_YARD, -1, -1)
    return bid ? city.get_storage_yard(bid).resource_state(RESOURCE_POTTERY) : -1
}

function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(100000)
    __city_resource_set_produce(RESOURCE_POTTERY, true)
    __city_resources_available()

    var og = warehouses_place_yard(false)
    var enhanced = warehouses_place_yard(true)
    __log_info_native('[test:warehouses_dont_accept] new yard pottery state: og=' + og + ' enhanced=' + enhanced)

    if (og == STORAGE_STATE_ACCEPT) {
        __log_marker('warehouses_dont_accept_og_accepts_ok')
    }
    if (enhanced == STORAGE_STATE_REFUSE) {
        __log_marker('warehouses_dont_accept_new_yard_refuses_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] warehouses_dont_accept_og_accepts_ok')
        && __test_find_inlog('[test-marker] warehouses_dont_accept_new_yard_refuses_ok')
}
