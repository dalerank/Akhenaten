require tests/integral_test

// gameplay_save_year_kingdome_rating removes the yearly loss of one point of kingdom rating.

let RATING = 50

function rating_change(keep_rating : bool) : int {
    set_feature("gameplay_save_year_kingdome_rating", keep_rating)
    test_finance_last_year_set("tribute_not_paid_last_year", 0)
    test_finance_last_year_set("tribute_not_paid_total_years", 0)
    test_finance_last_year_set("income_total", 1000)
    test_finance_last_year_set("expenses_total", 1000)
    test_kingdom_set_rating(RATING)
    test_city_ratings_update(1)
    return test_kingdom_rating() - RATING
}

[export]
function run_test() {
    test_ensure_city_session()
    let open_play = scenario_is_open_play()
    set_scenario_is_open_play(false)
    test_simtime_set_month(1)

    let og = rating_change(false)
    check_equal(rating_change(true) - og, 1, "the yearly point the feature saves")
    set_scenario_is_open_play(open_play)
}
