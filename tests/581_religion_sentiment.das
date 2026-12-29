require tests/integral_test

let FEATURE = "gameplay_change_religion_coverage_influence_sentiment"
let GOD_STATUS_KNOWN = 1

[export]
function run_test() {
    test_reload_city_session()
    test_set_god_status(God.god_ra, GOD_STATUS_KNOWN)

    set_feature(FEATURE, false)
    check_equal(test_sentiment_religion_contribution(), 0, "OG: a city without temples")
    set_feature(FEATURE, true)
    check_equal(test_sentiment_religion_contribution(), -3, "Enhanced: a city without temples")
}
