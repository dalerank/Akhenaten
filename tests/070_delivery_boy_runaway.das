require tests/integral_test

let RUNAWAY = 132
let STOCK = 50

[export]
function run_test() {
    test_ensure_city_session()
    set_feature("gameplay_change_delivery_boy_goes_to_market_alone", false)
    set_feature("gameplay_change_follower_runaway", true)
    let bazaar = create_building(BuildingType.bazaar)
    let tile = building_tile(bazaar)
    let buyer = create_figure(FigureType.market_buyer, tile + int2(2, 0))
    let boy = create_figure(FigureType.delivery_boy, tile + int2(3, 0))
    test_figure_set_home(buyer, bazaar)
    test_figure_set_home(boy, bazaar)
    test_figure_set_leading(boy, buyer)
    test_figure_set_collecting_item(boy, 0)
    test_bazaar_set_inventory(bazaar, 0, STOCK)

    test_figure_kill(buyer)
    test_figure_action_perform(boy)
    check(figure_is_valid(boy) && is_alive(boy), "the boy lives on without his buyer")
    check_equal(figure_get_action_state(boy), RUNAWAY, "the action of the boy")
    check_equal(test_bazaar_get_inventory(bazaar, 0), STOCK, "the food of the bazaar")
    for (_ in range(8)) {
        test_figure_action_perform(boy)
    }
    check_equal(test_bazaar_get_inventory(bazaar, 0), STOCK, "the food of the bazaar while the boy runs")
}
