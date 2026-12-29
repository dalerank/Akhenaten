require tests/military

// OG military academy: one in a city, it sends no walker but labor seekers, and only a full staff trains recruits. An
// untrained recruit brings the experience of the legion from 40 down to 20.

let ACADEMY = BuildingType.military_academy
let FULL_STAFF = 25

function experience_after_recruit(recruiter, legion : int) : int {
    get_formation(legion).experience = uint16(40)
    check(recruit_soldier(recruiter), "an archer is recruited")
    return int(get_formation(legion).experience)
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    for (kind in fixed_array(ACADEMY, BuildingType.recruiter, BuildingType.fort_archers)) {
        allow_building(kind)
    }
    let academy = create_building(ACADEMY, map_center())
    check(unique_building_built(ACADEMY), "one academy in a city")

    let magistrates = test_count_figures(FigureType.magistrate)
    let seekers = test_count_figures(FigureType.labor_seeker)
    test_building_set_workers(academy, FULL_STAFF)
    test_building_spawn_figure(academy)
    check_equal(test_count_figures(FigureType.magistrate), magistrates, "magistrates")
    check(test_count_figures(FigureType.labor_seeker) >= seekers, "labor seekers, {seekers} before")

    test_building_set_workers(academy, 10)
    let recruiter = create_building(BuildingType.recruiter, map_center() + int2(8, 0))
    let fort = create_building(BuildingType.fort_archers, map_center() + int2(12, 0))
    test_fort_update_recruit_status(fort)
    check_equal(experience_after_recruit(recruiter, formation_of(fort)), 20, "the experience with 10 workers")
    test_building_set_workers(academy, FULL_STAFF)
    check_not_equal(experience_after_recruit(recruiter, formation_of(fort)), 20, "the experience with a full staff")
}
