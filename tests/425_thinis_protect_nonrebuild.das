require tests/integral_test

let THINIS = 23
let MAP_ONLY = fixed_array(BuildingType.temple_complex_osiris, BuildingType.family_mansion, BuildingType.personal_mansion)
let UPGRADES = fixed_array(BuildingType.temple_complex_altar_amon, BuildingType.temple_complex_oracle_thoth)

[export]
function run_test() {
    game_load_mission(THINIS, 0)
    for (kind in MAP_ONLY) {
        check(!scenario_building_allowed(int(kind)), "{kind} cannot be built")
    }
    for (kind in UPGRADES) {
        check(scenario_building_allowed(int(kind)), "{kind} can be built")
    }
}
