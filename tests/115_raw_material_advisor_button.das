require tests/integral_test

// OG shows one advisor button in the info window of a mine: the labor advisor.

[export]
function run_test() {
    test_ensure_city_session()
    city_set_advisor_available(int(Advisor.labor), 1)
    with_info_window(create_building(BuildingType.copper_mine)) {
        check_info_advisors(Advisor.labor)
    }
}
