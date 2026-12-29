require tests/integral_test

// OG allows 6 forts, gameplay_enable_extra_forts 10.

let FEATURE = "gameplay_enable_extra_forts"
let FORT = BuildingType.fort_infantry
let OG_FORTS = 6

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(1000000)
    allow_building(BuildingType.recruiter)
    allow_building(BuildingType.fort_ground)

    set_feature(FEATURE, false)
    check_equal(city().max_forts, OG_FORTS, "the fort limit in OG")
    for (_ in range(OG_FORTS)) {
        check_building_placed(test_building_place(FORT), FORT)
    }
    check_equal(test_building_place(FORT), 0, "a seventh fort in OG")

    set_feature(FEATURE, true)
    check_equal(city().max_forts, 10, "the fort limit with the feature")
    check_building_placed(test_building_place(FORT), FORT)
    check_equal(city().num_forts, OG_FORTS + 1, "forts in the city")
}
