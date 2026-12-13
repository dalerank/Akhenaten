function cart_tick_skip(bid, feature, amount) {
    game_features.set('gameplay_change_cart_speed_depends_quntity', feature)
    var skip = __test_building_create_cartpusher_tick_skip(bid, amount)
    var cart = city.get_building(bid).get_figure(BUILDING_SLOT_CARTPUSHER)
    if (cart && cart.id) {
        __test_figure_kill(cart.id)
    }
    return skip
}

function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)
    var bid = __test_building_create(BUILDING_GRANARY, -1, -1)
    if (!bid) {
        __log_info_native('[test:cart_speed_quantity] granary create failed')
        __test_signal_ready()
        return
    }

    var og_full = cart_tick_skip(bid, false, 800)
    var light = cart_tick_skip(bid, true, 100)
    var half = cart_tick_skip(bid, true, 400)
    var full = cart_tick_skip(bid, true, 800)
    __log_info_native('[test:cart_speed_quantity] tick skip og 800=' + og_full + ' enhanced 100=' + light
        + ' 400=' + half + ' 800=' + full)

    if (og_full == 0) {
        __log_marker('cart_speed_quantity_og_same_speed_ok')
    }
    if (light == 0 && half == 1 && full == 2) {
        __log_marker('cart_speed_quantity_heavy_slower_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] cart_speed_quantity_og_same_speed_ok')
        && __test_find_inlog('[test-marker] cart_speed_quantity_heavy_slower_ok')
}
