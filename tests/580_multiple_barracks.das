require tests/integral_test

// OG allows one recruiter in a city, gameplay_change_multiple_barracks more.

let FEATURE = "gameplay_change_multiple_barracks"
let RECRUITER = BuildingType.recruiter

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(100000)

    set_feature(FEATURE, false)
    let first = test_building_place(RECRUITER)
    check_building_placed(first, RECRUITER)
    check_equal(test_building_place(RECRUITER), 0, "a second recruiter in OG")

    set_feature(FEATURE, true)
    let second = test_building_place(RECRUITER)
    check_building_placed(second, RECRUITER)
    check_not_equal(second, first, "the second recruiter")
}
