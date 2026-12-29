require tests/integral_test
require strings

// The info window of a library: the description (87.1), the staffing or road line (87.2/87.3) and the papyrus.

[export]
function run_test() {
    test_ensure_city_session()
    with_info_window(create_building(BuildingType.library)) {
        let warning = test_info_ui_text("warning_text")
        check(find(warning, loc("#library_info")) >= 0, "the description: {warning}")
        let workers = test_info_ui_text("workers_desc")
        check(find(workers, loc("#library_info_idle")) >= 0 || find(workers, loc("#building_no_road_access")) >= 0,
            "the staffing line: {workers}")
        check_not_equal(test_info_ui_text("resource_stored"), "", "the papyrus line")
    }
}
