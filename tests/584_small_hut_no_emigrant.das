require tests/integral_test

// The four people of a crude hut emigrate in OG and stay with gameplay_change_small_hut_not_create_emigrant.

let FEATURE = "gameplay_change_small_hut_not_create_emigrant"
let PEOPLE = 4

[export]
function run_test() {
    test_reload_city_session()
    let hut = create_building(BuildingType.house_crude_hut)
    check(test_house_set_population(hut, PEOPLE) >= 1, "people live in the hut")

    set_feature(FEATURE, false)
    check_equal(test_migration_send_emigrants(PEOPLE), PEOPLE, "emigrants in OG")
    set_feature(FEATURE, true)
    check_equal(test_migration_send_emigrants(PEOPLE), 0, "emigrants with the feature")
}
