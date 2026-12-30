require tests/services

let MORTUARY = BuildingType.mortuary
let ALTAR_UPGRADE = 1
let LINEN = fixed_array(5, 10, 20, 40, 60)
let ALTAR_LINEN = fixed_array(0, 6, 12, 28, 54)
let OFF_BY_DEFAULT = fixed_array("gameplay_change_mortuary_service_cap", "gameplay_change_mortuary_linen_upkeep",
    "gameplay_change_mortuary_mothballed_linen")

[export]
function run_test() {
    for (feature in OFF_BY_DEFAULT) {
        check(!game_feature_default_bool(feature), "{feature} is off by default")
    }
    set_feature(OFF_BY_DEFAULT[0], false)
    test_reload_city_session()
    test_set_treasury(100000)
    let embalmers = Service(kind = MORTUARY, walker = FigureType.embalmer, staff = 8)
    let mortuary = place_service(embalmers)
    city_remove_figures(int(FigureType.embalmer))
    let cost = LINEN[difficulty_level()]
    embalmers.check_paid_on_spawn(mortuary, Resource.linen, cost)

    let second = place_service(embalmers)
    add_goods(second, Resource.linen, cost)
    embalmers.check_spawn_delay(second, 3)
    check_goods_discount(second, Resource.linen, BuildingType.temple_complex_seth, ALTAR_UPGRADE, LINEN, ALTAR_LINEN)
    let served = embalmers.check_coverage(mortuary, "mortuary", 50)

    check_by_difficulty(MORTUARY, "cost", fixed_array(20, 80, 100, 120, 150))
    check_by_difficulty(MORTUARY, "fire_risk", fixed_array(4, 17, 20, 24, 30))
    check_equal(test_building_dcy(MORTUARY, "damage_risk", 0), 0, "damage risk")

    set_feature("gameplay_change_walker_phrases_remake", true)
    let phrase = string(test_figure_phrase(served.walker))
    check(ends_with(phrase, ".WAV"), "an embalmer speaks, {phrase}")
    test_city_problem_set("health", 20)
    check(ends_with(string(test_figure_phrase(served.walker)), ":embalmer_e01.WAV"), "an embalmer in a sick city")
}
