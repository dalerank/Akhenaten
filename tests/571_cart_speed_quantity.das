require tests/integral_test

// Every cart walks at one speed in OG; with gameplay_change_cart_speed_depends_quntity a loaded one skips ticks.

function cart_tick_skip(granary : int; by_load : bool; amount : int) : int {
    set_feature("gameplay_change_cart_speed_depends_quntity", by_load)
    let skip = test_building_create_cartpusher_tick_skip(granary, amount)
    let cart = building_get_figure_id(granary, int(BuildingSlot.cartpusher))
    if (cart != 0) {
        test_figure_kill(cart)
    }
    return skip
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    let granary = create_building(BuildingType.granary)

    check_equal(cart_tick_skip(granary, false, 800), 0, "ticks skipped with 800 in OG")
    check_equal(cart_tick_skip(granary, true, 100), 0, "ticks skipped with 100")
    check_equal(cart_tick_skip(granary, true, 400), 1, "ticks skipped with 400")
    check_equal(cart_tick_skip(granary, true, 800), 2, "ticks skipped with 800")
}
