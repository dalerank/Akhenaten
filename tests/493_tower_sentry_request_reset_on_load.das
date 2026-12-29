require tests/integral_test

// A tower sentry request from one game must not survive loading another one.

let SAVE = "t791"

[export]
function run_test() {
    test_ensure_city_session()

    test_tower_sentry_request_clear()
    check(test_save_memory(SAVE), "the save")
    test_barracks_request_tower_sentry()
    check(building_barracks_has_tower_sentry_request() != 0, "the request is set")

    check(test_load_memory(SAVE), "the load")
    check(building_barracks_has_tower_sentry_request() == 0, "no request after the load")
}
