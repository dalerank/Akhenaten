require tests/services

let STATION = BuildingType.police_station

[export]
function run_test() {
    test_reload_city_session()
    check_by_difficulty(STATION, "cost", fixed_array(6, 24, 30, 36, 45))
    check_by_difficulty(STATION, "fire_risk", fixed_array(2, 8, 10, 12, 15))
    check_equal(test_building_dcy(STATION, "damage_risk", 0), 0, "damage risk")
    check_equal(test_building_dcy(STATION, "laborers", 0), 6, "laborers")
}
