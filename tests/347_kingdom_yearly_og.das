require tests/integral_test

// OG update_kingdom_yearly (city/ratings.c): -1 a year from the third mission on (and on custom maps), +1 when
// the tribute was paid and last year's expenses were below its income, -3/-5/-8 by unpaid tribute years; and a
// Ra temple complex adds +1 after the yearly ratings (building/temple_complex.c).

let RATING = 50
let INCOME = 1000

function rating_after_year(rating, expenses, unpaid_years : int) : int {
    test_finance_last_year_set("tribute_not_paid_last_year", unpaid_years > 0 ? 1 : 0)
    test_finance_last_year_set("tribute_not_paid_total_years", unpaid_years)
    test_finance_last_year_set("income_total", INCOME)
    test_finance_last_year_set("expenses_total", expenses)
    test_kingdom_set_rating(rating)
    test_city_ratings_update(1)
    return test_kingdom_rating()
}

function rating_after_ra_year() : int {
    test_kingdom_set_rating(RATING)
    ra_complex_year()
    return test_kingdom_rating()
}

[export]
function run_test() {
    test_ensure_city_session()
    // The default map is open play, where the kingdom rating stays 50.
    let open_play = scenario_is_open_play()
    set_scenario_is_open_play(false)
    test_simtime_set_month(1)

    let even = rating_after_year(RATING, INCOME, 0)
    check_equal(rating_after_year(RATING, 900, 0) - even, 1, "a year with a profit")
    for (penalty, years in fixed_array(-3, -5, -8), count(1)) {
        check_equal(rating_after_year(RATING, 900, years) - even, penalty, "the tribute unpaid for {years} years")
    }
    check_equal(rating_after_year(2, 900, 3), 0, "the penalties do not wrap a rating of 2")

    check_equal(rating_after_ra_year(), RATING, "a year without a Ra complex")
    create_building(BuildingType.temple_complex_ra)
    test_city_buildings_update_tick()
    check_equal(rating_after_ra_year(), RATING + 1, "a year with a Ra complex")
    set_scenario_is_open_play(open_play)
}
