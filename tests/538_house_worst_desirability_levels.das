require tests/integral_test
require strings

// The house info panel names a nearby building that drags desirability down. Houses of the same or a
// higher level never count (OG: only lower-level houses and non-house buildings), even though every low
// house has a negative desirability of its own.

let BUILDING_NAMES = 41

function reason_next_to(neighbour : BuildingType; tile : int2) : string {
    let house = create_building(BuildingType.house_meager_shanty, tile)
    create_building(neighbour, tile + int2(1, 0))
    test_house_set_population(house, 5)
    set_building_properties(house, {
        "has_water_access" => 1, "has_well_access" => 1, "water_supply" => 1, "entertainment" => 100,
        "bazaar_access" => 1, "fancy_bazaar_access" => 1, "education" => 3, "num_gods" => 3, "dentist" => 100,
        "magistrate" => 100, "health" => 100 })
    var b = building_at(house)
    for (slot in range(4)) {
        b.set_house_food(slot, 100)
        test_house_set_good(house, slot, 20)
    }
    set_building_property(house, "current_desirability", b.house_model().evolve_desirability.get() - 1)

    var reason : string
    with_info_window(house) {
        reason = test_info_ui_text("evolve_reason")
    }
    return reason
}

[export]
function run_test() {
    test_reload_city_session()
    let tile = map_center() - int2(20, 0)

    let low = loc("#cannot_evolve_cause_low_desirability")
    check_equal(reason_next_to(BuildingType.house_meager_shanty, tile), low, "a neighbour of the same level")
    check_equal(reason_next_to(BuildingType.house_common_shanty, tile + int2(15, 0)), low, "a neighbour of a higher level")

    let reason = reason_next_to(BuildingType.house_sturdy_hut, tile + int2(30, 0))
    let name = loc(BUILDING_NAMES, int(BuildingType.house_sturdy_hut))
    check(find(reason, name) >= 0, "the reason next to a lower level names {name}: {reason}")
    test_reload_city_session()
}
