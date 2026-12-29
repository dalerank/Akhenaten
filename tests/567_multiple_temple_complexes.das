require tests/integral_test

// OG allows one temple complex in a city, gameplay_change_multiple_temple_complexes one of each god.

let FEATURE = "gameplay_change_multiple_temple_complexes"
let others = fixed_array(BuildingType.temple_complex_ra, BuildingType.temple_complex_osiris,
    BuildingType.temple_complex_seth, BuildingType.temple_complex_bast)

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(1000000)

    set_feature(FEATURE, false)
    let first = test_building_place(BuildingType.temple_complex_ptah)
    check_building_placed(first, BuildingType.temple_complex_ptah)
    check_equal(test_building_place(BuildingType.temple_complex_ra), 0, "a second temple complex in OG")

    set_feature(FEATURE, true)
    for (kind in others) {
        check_building_placed(test_building_place(kind), kind)
    }
}
