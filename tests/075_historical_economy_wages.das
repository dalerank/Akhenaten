require tests/integral_test

// gameplay_enhanced_historical_economy (default off): a part of the monthly wages is paid in grain from the
// granaries; without grain the treasury pays all of it.

let FEATURE = "gameplay_enhanced_historical_economy"
let WAGES = 30
let WORKERS = 2000
let MONTHLY = WAGES * WORKERS / 10 / 12

struct Payment {
    treasury : int
    grain : int
    grain_deben : int
}

function pay_wages(granary, grain : int) : Payment {
    test_set_treasury(100000)
    set_city_finance_wages_so_far(0)
    set_city_finance_wages_grain_deben_so_far(0)
    set_city_finance_wage_rate_paid_this_year(0)
    check(test_granary_set_resource(granary, Resource.grain, grain) != 0, "the granary holds {grain} grain")

    let grain_before = test_granary_amount(granary, int(Resource.grain))
    let treasury = city_finance_treasury()
    city_finance_pay_monthly_wages()
    return Payment(treasury = treasury - city_finance_treasury(),
        grain = grain_before - test_granary_amount(granary, int(Resource.grain)),
        grain_deben = city_finance_wages_grain_deben_so_far())
}

[export]
function run_test() {
    test_ensure_city_session()
    check(!game_feature_default_bool(FEATURE), "the feature is off by default")
    let granary = create_building(BuildingType.granary)
    set_city_finance_wages(WAGES)
    set_city_labor_workers_employed(WORKERS)

    set_feature(FEATURE, false)
    let money = pay_wages(granary, 400)
    check_equal(money.treasury, MONTHLY, "the treasury pays without the feature")
    check_equal(money.grain, 0, "grain paid without the feature")
    check_equal(money.grain_deben, 0, "the grain part without the feature")

    set_feature(FEATURE, true)
    let split = pay_wages(granary, 400)
    check(split.grain > 0, "grain leaves the granary")
    check(split.grain_deben > 0, "the grain pays {split.grain_deben} deben")
    check_equal(split.treasury + split.grain_deben, MONTHLY, "treasury and grain together")
    check_equal(city_finance_wages_so_far(), MONTHLY, "the wages of the year")

    let fallback = pay_wages(granary, 0)
    check_equal(fallback.treasury, MONTHLY, "the treasury pays with an empty granary")
    check_equal(fallback.grain_deben, 0, "the grain part with an empty granary")
}
