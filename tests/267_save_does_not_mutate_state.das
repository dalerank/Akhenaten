require tests/integral_test

let SAVE = "test_267_save"
let BOUGHT = 150
let SOLD = 250
let DRAW_ROUTING = 2

[export]
function run_test() {
    test_ensure_city_session()
    let trader = test_empire_trader_create_with(Resource.pottery, BOUGHT, SOLD)
    check(trader >= 0, "a trader is created")
    let laborer = create_figure(FigureType.laborer)
    test_figure_set_draw_mode(laborer, DRAW_ROUTING)
    for (i in range(2)) {
        check(test_save_memory(SAVE), "the city is saved")
        check_equal(test_empire_trader_bought_at(trader, Resource.pottery), BOUGHT, "bought after the save {i}")
        check_equal(test_empire_trader_sold_at(trader, Resource.pottery), SOLD, "sold after the save {i}")
        check_equal(test_figure_draw_mode(laborer), DRAW_ROUTING, "the draw mode after the save {i}")
    }
    test_drop_memory_save(SAVE)
    test_empire_trader_release(trader)
}
