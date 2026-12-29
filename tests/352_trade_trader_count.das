require tests/integral_test

// OG trader_size / free_trader_slot: traders a city may have at once, from its route limits
// (>2500 -> 3, >1500 -> 2, >0 -> 1, averaged over the goods and rounded up), capped by
// empire_trade_rules.max_traders_per_city, none while trader_blocked.

let GOOD = Resource.pottery
let TRADER_SLOTS = 3
let SOME_TRADER = 9000

function clear_traders(partner : int) {
    for (slot in range(TRADER_SLOTS)) {
        test_empire_city_set_trader_figure(partner, slot, 0)
    }
}

// Fills the free slots of the city one by one.
function accepted_traders(partner : int) : int {
    clear_traders(partner)
    var traders = 0
    while (traders <= TRADER_SLOTS) {
        let slot = test_empire_city_free_trader_slot(partner)
        if (slot < 0) {
            break
        }
        test_empire_city_set_trader_figure(partner, slot, SOME_TRADER + traders)
        traders++
    }
    clear_traders(partner)
    return traders
}

function check_traders(partner, want : int; what : string) {
    check_equal(test_empire_city_trader_size(partner), want, "the trader size, {what}")
    check_equal(accepted_traders(partner), want, "the traders, {what}")
}

[export]
function run_test() {
    test_reload_city_session()
    let partner = find_trade_city(GOOD)
    let og_cap = test_empire_set_max_traders_per_city(TRADER_SLOTS)
    check_equal(og_cap, TRADER_SLOTS, "max_traders_per_city of the config")

    for (limit, want in fixed_array(0, 1500, 2500, 4000), count()) {
        test_empire_city_trade_only(partner, GOOD, limit)
        check_traders(partner, want, "a limit of {limit}")
    }
    test_empire_city_trade_only(partner, GOOD, 4000)
    test_empire_city_add_trade(partner, Resource.beer, 1500)
    check_traders(partner, 2, "(3 + 1) / 2")
    test_empire_city_trade_only(partner, GOOD, 4000)
    test_empire_city_add_trade(partner, Resource.beer, 2500)
    check_traders(partner, 3, "(3 + 2) / 2 rounded up")

    test_empire_city_trade_only(partner, GOOD, 4000)
    for (cap, want in fixed_array(2, 1, 5), fixed_array(2, 1, 3)) {
        test_empire_set_max_traders_per_city(cap)
        check_equal(accepted_traders(partner), want, "the traders with a cap of {cap}")
    }
    test_empire_set_max_traders_per_city(og_cap)

    test_empire_city_set_trader_blocked(partner, 1)
    check_equal(accepted_traders(partner), 0, "the traders of a blocked city")
    test_empire_city_set_trader_blocked(partner, 0)
    check_equal(accepted_traders(partner), 3, "the traders of an unblocked city")
}
