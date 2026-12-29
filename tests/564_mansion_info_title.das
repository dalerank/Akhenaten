require tests/integral_test
require strings

// The titles of the three mansion windows are texts, not unresolved keys.

[export]
function run_test() {
    test_ensure_city_session()
    for (kind in fixed_array(BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.dynasty_mansion)) {
        with_info_window(create_building(kind)) {
            let title = test_info_ui_text("title")
            check_not_equal(title, "", "the title of {kind}")
            check(find(title, "$\{") < 0, "the title of {kind} is a text: {title}")
        }
    }
}
