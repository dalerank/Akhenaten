require tests/integral_test

// Unemployment lowers the immigration only with gameplay_change_migration_unemployment; OG looks at the sentiment.

let UNEMPLOYMENT = 45

function migration(by_unemployment : bool; unemployment : int) : int {
    set_feature("gameplay_change_migration_unemployment", by_unemployment)
    test_sentiment_set(80)
    set_city_labor_unemployment_percentage(unemployment)
    return test_migration_update_status()
}

[export]
function run_test() {
    test_reload_city_session()

    check_equal(migration(false, UNEMPLOYMENT), 100, "the migration in OG")
    check_equal(test_migration_percentage_by_unemployment(), 0, "the part of the unemployment in OG")

    check(migration(true, UNEMPLOYMENT) < 100, "the unemployment lowers the migration")
    check(test_migration_percentage_by_unemployment() < 0, "the part of the unemployment is negative")
    check_equal(migration(true, 0), 100, "the migration without unemployment")
}
