require tests/integral_test

// OG prosperity (city/ratings.c): recomputed only in months 0/3/6/9, capped by the house models' prosperity
// weighted by population, and changed by the OG terms (finances +5/-8, trade +-1, unemployment +2..-3, wages
// +2..-3, tribute -1, senet +1). The wage term reads wage_rate_paid_last_year / 12, so the yearly sum must add
// the wage rate each month, not the money paid.

let ZERO_FIELDS = fixed_array("taxes", "exports", "donated", "gold_delivered", "imports", "wages", "construction",
    "construction_this_year", "interest", "salary", "tribute_not_paid_last_year", "senet_house_plays")
let RATING = 50

function set_last_year(values : table<string; int>) {
    for (name, value in keys(values), values(values)) {
        test_finance_last_year_set(name, value)
    }
}

function prosperity_change(values : table<string; int>) : int {
    for (name in ZERO_FIELDS) {
        test_finance_last_year_set(name, 0)
    }
    set_last_year({ "workers_needed" => 0, "unemployment_percentage" => 7, "wages_kingdome" => 30,
        "wage_rate_paid_last_year" => 30 * 12 })
    set_last_year(values)
    test_ratings_set(city().culture_rating, RATING, 100)
    test_city_update_prosperity()
    return city().prosperity_rating - RATING
}

function check_cap() {
    let hut = create_building(BuildingType.house_crude_hut)
    let apartment = create_building(BuildingType.house_spacious_apartment)
    let hut_people = test_house_set_population(hut, 5)
    let apartment_people = test_house_set_population(apartment, 15)
    let hut_prosperity = test_house_model_value(hut, "prosperity")
    let apartment_prosperity = test_house_model_value(apartment, "prosperity")
    check_not_equal(hut_prosperity, apartment_prosperity, "the prosperity of the two models")

    let sum = hut_prosperity * hut_people + apartment_prosperity * apartment_people
    test_simtime_set_month(1)
    test_city_ratings_update(0)
    check_equal(city_get_rating_property_int("prosperity_max"), sum / (hut_people + apartment_people), "the cap")
}

function check_quarterly() {
    check(city_get_rating_property_int("prosperity_max") < 100, "the cap lowers a rating of 100")
    for (month in range(12)) {
        test_ratings_set(city().culture_rating, 100, 100)
        test_simtime_set_month(month)
        test_city_ratings_update(0)
        check_equal(city().prosperity_rating != 100, month % 3 == 0, "the rating changes in the month {month}")
    }
}

function check_terms() {
    let base = prosperity_change({ "taxes" => 0 })
    let good = prosperity_change({ "taxes" => 1000, "exports" => 200, "imports" => 100, "unemployment_percentage" => 2,
        "wage_rate_paid_last_year" => 36 * 12, "senet_house_plays" => 1 })
    let bad = prosperity_change({ "imports" => 1000, "exports" => 100, "unemployment_percentage" => 25,
        "wage_rate_paid_last_year" => 19 * 12, "tribute_not_paid_last_year" => 1 })
    let short_staffed = prosperity_change({ "workers_needed" => 10 })
    check_equal(good - base, 5 + 1 + 2 + 2 + 1, "profit, trade, employment, wages, senet")
    check_equal(bad - base, -8 - 1 - 3 - 3 - 1, "loss, trade, unemployment, wages, tribute")
    check_equal(short_staffed - base, -1, "workers needed")
}

[export]
function run_test() {
    test_reload_city_session()
    check_cap()
    check_quarterly()
    check_terms()

    set_city_finance_wages(33)
    set_city_finance_wage_rate_paid_this_year(0)
    city_finance_pay_monthly_wages()
    city_finance_pay_monthly_wages()
    check_equal(city_finance_wage_rate_paid_this_year(), 66, "the wage rate summed over two months")
}
