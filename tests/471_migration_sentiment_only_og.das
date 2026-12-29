require tests/integral_test

// OG city_migration_update (sentiment.c): the migration percentage comes from the city sentiment alone;
// unemployment reaches it only through the sentiment. Issue #724: sentiment 67 with 28% unemployment gave -5
// and immigration stopped.

struct Case {
    sentiment : int
    unemployment : int
    percentage : int
}

let cases = fixed_array(
    Case(sentiment = 67, unemployment = 28, percentage = 75),
    Case(sentiment = 70, unemployment = 54, percentage = 75),
    Case(sentiment = 80, unemployment = 100, percentage = 100),
    Case(sentiment = 71, unemployment = 0, percentage = 100),
    Case(sentiment = 61, unemployment = 0, percentage = 75),
    Case(sentiment = 60, unemployment = 30, percentage = 50),
    Case(sentiment = 50, unemployment = 0, percentage = 50),
    Case(sentiment = 49, unemployment = 0, percentage = 0),
    Case(sentiment = 41, unemployment = 0, percentage = 0),
    Case(sentiment = 40, unemployment = 0, percentage = -10),
    Case(sentiment = 31, unemployment = 0, percentage = -10),
    Case(sentiment = 30, unemployment = 0, percentage = -25),
    Case(sentiment = 21, unemployment = 0, percentage = -25),
    Case(sentiment = 20, unemployment = 0, percentage = -50),
    Case(sentiment = 0, unemployment = 0, percentage = -50))

[export]
function run_test() {
    set_feature("gameplay_change_migration_unemployment", false)
    test_reload_city_session()

    for (row in cases) {
        test_sentiment_set(row.sentiment)
        test_finance_last_year_set("unemployment_percentage", row.unemployment)
        check_equal(test_migration_update_status(), row.percentage,
            "migration at sentiment {row.sentiment} and {row.unemployment}% unemployment")
    }
}
