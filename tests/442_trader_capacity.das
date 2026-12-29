require tests/integral_test

// The capacity of a trader's trip: 800 for a caravan and 1200 for a ship, a random part of it with
// gameplay_change_trader_random_capacity, 1600 for both with gameplay_change_trader_capacity_1600. A trader keeps
// the capacity it was created with, and buys and trades up to it.

let CAPACITY_1600 = "gameplay_change_trader_capacity_1600"
let CARAVAN = FigureType.trade_caravan
let SHIP = FigureType.trade_ship

[export]
function run_test() {
    set_feature("gameplay_change_trader_per_good_1600", false)
    test_reload_city_session()
    set_feature(CAPACITY_1600, false)
    set_feature("gameplay_change_trader_random_capacity", true)
    check_equal(test_trader_static_max_capacity(CARAVAN), 800, "the capacity of a caravan")
    check_equal(test_trader_static_capacity_random(CARAVAN), 701, "the random part of a caravan")
    check_equal(test_trader_static_max_capacity(SHIP), 1200, "the capacity of a ship")

    city_remove_figures(int(CARAVAN))
    city_remove_figures(int(SHIP))
    let rolled = roll_trader_capacity(CARAVAN, 100, 800)
    check(rolled.x >= 100, "the smallest rolled capacity {rolled.x}")
    check_equal(rolled.y, 800, "the largest rolled capacity")

    set_feature(CAPACITY_1600, true)
    let ship = create_figure(SHIP)
    check_equal(test_trader_capacity(ship), 1600, "a ship with the feature")
    set_feature(CAPACITY_1600, false)
    check_equal(test_trader_capacity(ship), 1600, "the ship keeps its capacity")

    // An exact 1600 is one of 1501 rolls, a sample near the top is enough.
    set_feature(CAPACITY_1600, true)
    let big = roll_trader_capacity(CARAVAN, 80, 1500)
    check(big.x >= 100, "the smallest rolled capacity with the feature {big.x}")
    check(big.y >= 1500, "the largest rolled capacity with the feature {big.y}")

    let caravan = create_figure(CARAVAN)
    let capacity = test_trader_capacity(caravan)
    test_trader_set_bought(caravan, clamp(capacity - 100, 0, 700))
    check_equal(test_trader_buy_under_capacity(caravan), 1, "a caravan buys below its capacity {capacity}")
    test_trader_set_bought(caravan, capacity)
    check_equal(test_trader_buy_under_capacity(caravan), 0, "a caravan buys at its capacity {capacity}")

    check_equal(test_empire_trader_has_traded_max(1200, 0, 1600), 0, "traded out at 1200 bought of 1600")
    check_equal(test_empire_trader_has_traded_max(1600, 0, 1600), 1, "traded out at 1600 bought of 1600")
    check_equal(test_empire_trader_has_traded_max(0, 1200, 1200), 1, "traded out at 1200 sold of 1200")
    city_remove_figures(int(CARAVAN))
    city_remove_figures(int(SHIP))
}
