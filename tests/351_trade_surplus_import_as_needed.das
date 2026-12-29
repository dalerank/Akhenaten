require tests/integral_test

// EXPORT_SURPLUS exports only above trade_export_keep; IMPORT_AS_NEEDED imports up to it
// (OG empire_can_export_resource_to_city / empire_can_import_resource_from_city).

let GOOD = Resource.pottery
let ANY_CITY = -1

function set_people(people : int) {
    test_set_city_population(people)
    test_trade_update_export_keep()
}

function set_trade(status : TradeStatus; amount : int) {
    test_city_set_trade(GOOD, int(status), amount)
}

function set_stock(amount : int) {
    test_city_set_yards_stored(GOOD, amount)
    check_equal(test_yards_stored(GOOD), amount, "the stock of pottery")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(500000)
    let partner = find_trade_city(GOOD)

    set_people(500)
    check_equal(test_trade_export_keep(GOOD), 400, "the city keeps")
    set_trade(TradeStatus.export_surplus, 0)
    set_stock(400)
    check(!test_empire_can_export_to(partner, GOOD), "no surplus at the keep")
    check(!test_empire_can_export_to(ANY_CITY, GOOD), "no surplus at the keep for any city")
    set_stock(500)
    check(test_empire_can_export_to(partner, GOOD), "a surplus above the keep")
    check(test_empire_can_export_to(ANY_CITY, GOOD), "a surplus above the keep for any city")
    set_people(3000)
    check(!test_empire_can_export_to(partner, GOOD), "a bigger city keeps 1600, 500 is no surplus")

    set_trade(TradeStatus.export, 500)
    check(!test_empire_can_export_to(partner, GOOD), "no export at the trading amount")
    set_trade(TradeStatus.export, 400)
    check(test_empire_can_export_to(partner, GOOD), "export above the trading amount")

    set_people(500)
    set_trade(TradeStatus.import_as_needed, 0)
    check_equal(test_empire_import_stock_limit(GOOD), 400, "import as needed stops at the keep")
    set_stock(400)
    check(!test_empire_can_import_from(partner, GOOD), "no import at the keep")
    set_stock(300)
    check(test_empire_can_import_from(partner, GOOD), "import below the keep")
    set_trade(TradeStatus.import, 200)
    check_equal(test_empire_import_stock_limit(GOOD), 200, "import stops at the trading amount")
    check(!test_empire_can_import_from(partner, GOOD), "no import above the trading amount")
}
