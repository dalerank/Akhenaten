require tests/integral_test

// Enhanced: houses of manor level and up give no labor to a labor seeker when the feature is on.

let FEATURE = "gameplay_change_nobles_dont_provide_labor"

[export]
function run_test() {
    test_ensure_city_session()
    check(!game_feature_default_bool(FEATURE), "the feature is off by default")

    let center = map_center()
    let manor = create_building(BuildingType.house_common_manor, center)
    let hut = create_building(BuildingType.house_crude_hut, center + int2(8, 0))
    check(test_house_set_population(manor, 40) >= 1, "people live in the manor")
    check(test_house_set_population(hut, 20) >= 1, "people live in the hut")

    let workshop = create_building(BuildingType.pottery_workshop, center - int2(6, 0))
    let manor_seeker = create_figure(FigureType.labor_seeker, center)
    let hut_seeker = create_figure(FigureType.labor_seeker, center + int2(8, 0))
    test_figure_set_home(manor_seeker, workshop)
    test_figure_set_home(hut_seeker, workshop)

    set_feature(FEATURE, false)
    check(test_figure_provide_service(manor_seeker) >= 1, "OG counts the manor")
    set_feature(FEATURE, true)
    check_equal(test_figure_provide_service(manor_seeker), 0, "the manor with the feature")
    check(test_figure_provide_service(hut_seeker) >= 1, "the hut still counts with the feature")
}
