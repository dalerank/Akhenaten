require tests/integral_test

// A trade caravan carries 8 loads in OG, 1600 with gameplay_change_trader_capacity_1600, and a random amount up to
// 800 only with gameplay_change_trader_random_capacity.

let CAPACITY_1600 = "gameplay_change_trader_capacity_1600"
let RANDOM_CAPACITY = "gameplay_change_trader_random_capacity"
let CARAVANS = 80

function check_every_caravan(capacity : int; what : string) {
    var different = 0
    for (_ in range(CARAVANS)) {
        different += test_trader_capacity(create_figure(FigureType.trade_caravan)) != capacity ? 1 : 0
    }
    check_equal(different, 0, "caravans that do not carry {capacity}, {what}")
    city_remove_figures(int(FigureType.trade_caravan))
}

[export]
function run_test() {
    test_reload_city_session()
    city_remove_figures(int(FigureType.trade_caravan))
    set_feature(RANDOM_CAPACITY, false)
    set_feature(CAPACITY_1600, false)
    check_every_caravan(800, "OG")
    set_feature(CAPACITY_1600, true)
    check_every_caravan(1600, "with the 1600 feature")

    set_feature(CAPACITY_1600, false)
    set_feature(RANDOM_CAPACITY, true)
    let rolled = roll_trader_capacity(FigureType.trade_caravan, 100, 800)
    check(rolled.x >= 100 && rolled.x < 800, "the smallest rolled capacity {rolled.x}")
    check_equal(rolled.y, 800, "the largest rolled capacity")
}
