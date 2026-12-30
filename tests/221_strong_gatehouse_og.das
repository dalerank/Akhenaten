require tests/industry
require tests/military

let GATE = BuildingType.gatehouse

[export]
function run_test() {
    check_equal(int(GATE), 171, "the type of a strong gatehouse")
    check_by_difficulty(GATE, "cost", fixed_array(60, 90, 150, 250, 300))
    check_equal(test_building_dcy(GATE, "laborers", 0), 9, "laborers")
    check_equal(test_building_dcy(GATE, "fire_risk", 0), 0, "fire risk")
    check_equal(test_building_dcy(GATE, "damage_risk", 0), 2, "damage risk")
    start_city(100000)
    check_gatehouse(GATE, 9)
}
