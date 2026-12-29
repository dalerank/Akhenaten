require tests/integral_test

// OG culture rating (city/ratings.c, city_data.c culture_records): the lowest of 11 coverage records
// (jugglers, musicians, dancers, senet, zoo, religion, school, library, dentist, physician, mortuary),
// and the advisor explanation is that record's index.

let records = fixed_array("booth", "bandstand", "pavilion", "senet_house", "zoo", "school", "library", "religion",
    "dentist", "physician", "mortuary")

function check_culture(lowered : table<string; int>; rating, explanation : int; what : string) {
    for (record in records) {
        test_coverage_set(record, lowered?[record] ?? 100)
    }
    test_city_update_culture()
    check_equal(city_get_rating_property_int("culture"), rating, "{what}: culture")
    check_equal(city_get_rating_property_int("culture_explanation"), explanation, "{what}: the lowest record")
}

[export]
function run_test() {
    test_ensure_city_session()

    check_culture({ "booth" => 100 }, 100, 0, "full coverage")
    check_culture({ "booth" => 0 }, 5, 0, "no jugglers")
    check_culture({ "religion" => 30 }, 25, 5, "religion 30")
    check_culture({ "school" => 50, "library" => 10 }, 60, 6, "school 50, library 10")
    check_culture({ "dentist" => 85 }, 65, 8, "dentist 85")
    check_culture({ "dentist" => 90 }, 100, 0, "dentist 90")
    check_culture({ "mortuary" => 99 }, 100, 0, "mortuary 99")
    check_culture({ "mortuary" => 79 }, 85, 10, "mortuary 79")
    check_culture({ "zoo" => 0, "senet_house" => 0 }, 50, 3, "no zoo, no senet house")
}
