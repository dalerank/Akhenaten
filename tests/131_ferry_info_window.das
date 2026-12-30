require tests/ferries

let FERRY_TEXTS = 159
let TOWER_TEXTS = 91
let NO_LANDING = 1

[export]
function run_test() {
    let pair = place_ferry_pair()
    test_building_release_slot(pair.south, 1)
    check_equal(ferry_partner_id(pair.north), 0, "the other landing")
    with_info_window(pair.north) {
        let title = string(test_info_ui_text("title"))
        check(find(title, loc(FERRY_TEXTS, 0)) >= 0, "the title {title}")
        check(find(title, loc(TOWER_TEXTS, 0)) < 0, "the title {title} is not of a tower")
        let warning = string(test_info_ui_text("warning_text"))
        check(!empty(warning) && find(warning, loc(FERRY_TEXTS, NO_LANDING)) >= 0, "the warning {warning}")
    }
}
