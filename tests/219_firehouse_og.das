require tests/integral_test

// OG fireman: with gameplay_og_fireman he takes 100 off the fire risk, without it he clears it (remake). The firehouse
// seeks labor below 101 houses and he roams 640.

let FIREHOUSE = BuildingType.firehouse
let FIREMAN = FigureType.fireman
let FIRE_RISK = 250
let REDUCTION = 100

function risk_after_service(hut : int) : int {
    building_at(hut).fire_risk = uint16(FIRE_RISK)
    test_figure_provide_service(create_figure(FIREMAN, building_tile(hut)))
    return int(building_at(hut).fire_risk)
}

[export]
function run_test() {
    set_feature("gameplay_og_fireman", true)
    test_ensure_city_session()
    check_equal(int(building_params(FIREHOUSE).min_houses_coverage), 101, "the houses for a labor seeker")
    check_equal(building_params(FIREHOUSE).building_size, 1, "the size of the firehouse")
    check_equal(test_building_dcy(FIREHOUSE, "laborers", 0), 6, "laborers")
    check_equal(test_figure_type_max_roam(FIREMAN), 640, "the roam length")

    let hut = create_building(BuildingType.house_crude_hut, map_center())
    check_equal(risk_after_service(hut), FIRE_RISK - REDUCTION, "the fire risk after a fireman in OG")
    set_feature("gameplay_og_fireman", false)
    check_equal(risk_after_service(hut), 0, "the fire risk after a fireman in the remake")
}
