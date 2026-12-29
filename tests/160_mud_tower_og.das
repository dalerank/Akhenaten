require tests/integral_test

// Mud tower OG model from Pharaoh_Model_*.txt: cost and damage by difficulty, laborers 6, fire 0,
// labor seeker threshold 51 (seek_labor limit in spawn_tower).

let TOWER = BuildingType.mud_tower
let cost = fixed_array(30, 120, 150, 180, 225)
let damage_risk = fixed_array(3, 12, 15, 18, 22)

[export]
function run_test() {
    for (difficulty, want_cost, want_damage in count(), cost, damage_risk) {
        check_equal(test_building_dcy(TOWER, "cost", difficulty), want_cost, "cost at difficulty {difficulty}")
        check_equal(test_building_dcy(TOWER, "damage_risk", difficulty), want_damage, "damage risk at difficulty {difficulty}")
    }
    check_equal(test_building_dcy(TOWER, "laborers", 0), 6, "laborers")
    check_equal(test_building_dcy(TOWER, "fire_risk", 0), 0, "fire risk")
    check_equal(building_get_static_params_property_int(int(TOWER), "min_houses_coverage"), 51, "labor seeker threshold")
}
