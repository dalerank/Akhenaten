require tests/integral_test

function fill_ages(first, last, per_age : int) {
    for (age in range(100)) {
        test_city_population_set_at_age(age, age >= first && age < last ? per_age : 0)
    }
}

function workers(retire_at_60 : bool) : int {
    set_feature("gameplay_change_retire_at_60", retire_at_60)
    city_labor_calculate_workers(1000, 0)
    return city_labor_workers_available()
}

[export]
function run_test() {
    test_ensure_city_session()
    set_feature("gameplay_change_fixed_workers", false)

    fill_ages(50, 60, 100)
    check_equal(workers(false), 0, "OG: workers aged 50-59")
    check_equal(workers(true), 600, "Enhanced: workers aged 50-59")

    fill_ages(20, 50, 100)
    check_equal(workers(false), 1800, "OG: workers aged 20-49")
    check_equal(workers(true), 1800, "Enhanced: workers aged 20-49")
}
