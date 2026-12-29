require tests/integral_test

// gameplay_change_trader_per_good_1600: a trader buys up to 1600 of every good, whatever it carries in total.

let FEATURE = "gameplay_change_trader_per_good_1600"
let CAP = 1600

[export]
function run_test() {
    test_ensure_city_session()
    set_feature("gameplay_change_trader_capacity_1600", false)

    set_feature(FEATURE, false)
    check_equal(test_empire_trader_per_good_cap(), 0, "the cap of a good in OG")
    check_equal(test_empire_trader_ignore_total_bag(), 0, "the total does not matter in OG")

    set_feature(FEATURE, true)
    check_equal(test_empire_trader_per_good_cap(), CAP, "the cap of a good")
    check_equal(test_empire_trader_ignore_total_bag(), 1, "the total does not matter")

    check_equal(test_empire_trader_buy_full_at(Resource.pottery, 1500), 0, "full of pottery at 1500")
    check_equal(test_empire_trader_buy_full_at(Resource.pottery, CAP), 1, "full of pottery at the cap")
    check_equal(test_empire_trader_buy_room_at(Resource.pottery, 1500), 100, "room for pottery at 1500")
    check_equal(test_empire_trader_buy_room_at(Resource.pottery, CAP), 0, "room for pottery at the cap")

    check_equal(test_empire_trader_two_goods_buy_full(CAP, 0), 10, "only pottery is full")
    check_equal(test_empire_trader_two_goods_buy_full(CAP, CAP), 11, "pottery and beer are full")
    check_equal(test_empire_trader_has_traded_max(CAP, 0, CAP), 0, "traded out at 1600")
    check_equal(test_empire_trader_has_traded_max(2 * CAP, 2 * CAP, CAP), 0, "traded out at 3200 and 3200")

    set_feature(FEATURE, false)
    check_equal(test_empire_trader_buy_full_at(Resource.pottery, CAP), 0, "full of pottery in OG")
    check_equal(test_empire_trader_has_traded_max(CAP, 0, CAP), 1, "traded out at 1600 in OG")
}
