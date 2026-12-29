require tests/animals

// OG spawn_hunting_lodge cart: it leaves with meat in the lodge, does not wait for the delay of the hunters, takes 100
// from the lodge and carries 100, twice as much with the oracle of an Osiris complex.

function cart_amount(lodge : int) : int {
    let cart = test_building_figure_id(lodge, int(BuildingSlot.cartpusher))
    return cart != 0 && figure_is_valid(cart) ? test_figure_carrying_amount(cart) : -1
}

function check_cart(lodge, amount : int; what : string) {
    city_remove_figures(int(FigureType.cart_pusher))
    test_building_set_figure_slot(lodge, int(BuildingSlot.cartpusher), 0)
    test_building_set_figure_spawn_delay(lodge, 0)
    get_building(lodge).store_resource(Resource.gamemeat, 100)
    test_hunting_lodge_spawn_figure(lodge)
    check_equal(cart_amount(lodge), amount, "the cart {what}")
    check_equal(lodge_meat(lodge), 0, "the meat left in the lodge {what}")
}

[export]
function run_test() {
    test_reload_city_session()
    let lodge = place_staffed_lodge()
    check_cart(lodge, 100, "of a staffed lodge")

    test_building_set_workers(lodge, 3)
    check_cart(lodge, 100, "during the delay of the hunters")
    check_equal(test_building_figure_spawn_delay(lodge), 1, "the cart does not reset the delay of the hunters")

    test_reload_city_session()
    test_set_treasury(10000)
    set_building_property(place_osiris_complex(), "temple_complex_upgrades", ORACLE_UPGRADE)
    check_cart(place_staffed_lodge(), 200, "with the oracle of Osiris")
}
