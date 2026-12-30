require tests/integral_test

let SAVE = "test_260_vars_overflow"
let VARIABLES = 40
let TEXT_LENGTH = 60

[export]
function run_test() {
    test_ensure_city_session()
    let text = repeat("x", TEXT_LENGTH)
    for (i in range(VARIABLES)) {
        test_scenario_var_set_string("aaa_overflow_{i / 10}{i % 10}", text)
    }
    save_and_load(SAVE)
    check_equal(test_scenario_var_string("aaa_overflow_00"), text, "the first variable after the load")
    check(mission_vars_count() < VARIABLES, "the save drops the last variables")
    check_log("do not fit the 2000-byte save chunk")
}
