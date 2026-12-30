require tests/industry
require tests/military

let GATE = BuildingType.mud_gatehouse

[export]
function run_test() {
    check_by_difficulty(GATE, "cost", fixed_array(50, 200, 250, 300, 375))
    check_by_difficulty(GATE, "damage_risk", fixed_array(3, 12, 15, 18, 22))
    check_equal(test_building_dcy(GATE, "laborers", 0), 3, "laborers")
    check_equal(test_building_dcy(GATE, "fire_risk", 0), 0, "fire risk")
    start_city(100000)
    check_gatehouse(GATE, 3)
}
