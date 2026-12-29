require tests/integral_test

// The info window of a granary opens (its init logs the marker).

[export]
function run_test() {
    test_ensure_city_session()
    with_info_window(create_building(BuildingType.granary)) {
        check_log("[test-marker] window_show:info_window_granary")
    }
}
