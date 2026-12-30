require tests/law

// OG service.c:661, walkers.c law_walker_action: a magistrate lowers the crime of houses within 2 tiles by 500, not below
// the base of the house level, and gives inhabited ones the courthouse for 96 days. min_max_seen is the highest crime it
// sees, no house counts. It roams 640 ticks and goes home.

let COURT_ACCESS = 96

function court_access(house : int) : int {
    return test_building_property_int(house, "magistrate")
}

function check_service(court : LawPost) {
    let magistrate = court.send_walker()
    let tile = figure_get_tile(magistrate)
    let near = create_crude_hut(tile + int2(1, 1), 10, 160)
    let empty = create_crude_hut(tile + int2(-1, 1), 0, 170)
    let far = create_crude_hut(tile + int2(1, 4), 10, 40)
    for (house in fixed_array(near, empty, far)) {
        set_building_property(house, "magistrate", 0)
    }

    check_equal(test_figure_provide_service(magistrate), 0, "houses that count")
    let least = CRUDE_HUT_CRIME[game_difficulty()]
    check_equal(crime_of(near), least, "the crime near the magistrate")
    check_equal(crime_of(empty), least, "the crime of an empty house near the magistrate")
    check_equal(crime_of(far), 40, "the crime 4 tiles away")
    check_equal(int(figure_at(magistrate).min_max_seen), 170, "the highest crime seen")
    check_equal(court_access(near), COURT_ACCESS, "the courthouse of a house near the magistrate")
    check_equal(court_access(empty), 0, "the courthouse of an empty house")
    check_equal(court_access(far), 0, "the courthouse of a house 4 tiles away")

    test_figure_provide_service(magistrate)
    check_equal(int(figure_at(magistrate).min_max_seen), least, "the highest crime seen on the second pass")
}

[export]
function run_test() {
    let court = start_law_post(BuildingType.courthouse, FigureType.magistrate, 10)
    check_service(court)
    check_law_walk(court)
}
