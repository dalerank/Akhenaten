require tests/monuments

let TEXTS = 178
let NAME = 82
let PROGRESS = 61
let SITE_CUT_OFF = 149
let NO_CARPENTERS = 16
let NO_STONEMASONS = 14
let COMPLETE = 142

function progress_line(percent : int) : string {
    return loc(TEXTS, PROGRESS).replace("[monument_name]", loc(TEXTS, NAME)).replace("[percent_complete]", "{percent}%")
}

function check_texts(id, status, percent : int) {
    with_info_window(id) {
        check_equal(string(test_info_ui_text("warning_text")), loc(TEXTS, status), "the status at {percent}%")
        check_equal(string(test_info_ui_text("progress_text")), percent < 100 ? progress_line(percent) : "", "the line at {percent}%")
    }
}

[export]
function run_test() {
    let monument = place_abu_simbel()
    test_destroy_buildings_of_type(BuildingType.carpenters_guild)
    test_destroy_buildings_of_type(BuildingType.stonemasons_guild)
    building_at(monument).distance_from_entry = int16(0)
    check_texts(monument, SITE_CUT_OFF, 0)
    building_at(monument).distance_from_entry = int16(10)
    check_texts(monument, NO_CARPENTERS, 0)
    test_abu_simbel_set_stage(monument, 12)
    check_texts(monument, NO_STONEMASONS, 21)

    let second_part = monument_parts(monument)[1]
    building_at(second_part).distance_from_entry = int16(10)
    check_texts(second_part, NO_STONEMASONS, 21)
    test_abu_simbel_set_stage(monument, 56)
    check_texts(monument, COMPLETE, 100)
}
