require tests/law

// OG service.c:657, walkers.c law_walker_action: a constable lowers the crime of houses within 2 tiles by 100, not below the
// base of the house level, min_max_seen keeps the highest crime seen, and no house counts. It roams 640 ticks and goes home.
// Killed, it leaves a corpse that disappears, and the station sends the next one.

let CONSTABLE = FigureType.constable

function check_service(station : LawPost) {
    let constable = station.send_walker()
    let tile = figure_get_tile(constable)
    let near = create_crude_hut(tile + int2(1, 1), 10, 240)
    let far = create_crude_hut(tile + int2(1, 4), 10, 40)
    check_equal(test_figure_provide_service(constable), 0, "houses that count")
    check_equal(crime_of(near), 140, "the crime near the constable")
    check_equal(crime_of(far), 40, "the crime 4 tiles away")
    check_equal(int(figure_at(constable).min_max_seen), 240, "the highest crime seen")

    test_figure_provide_service(constable)
    check_equal(int(figure_at(constable).min_max_seen), 140, "the highest crime seen on the second pass")
    test_figure_provide_service(constable)
    check_equal(crime_of(near), CRUDE_HUT_CRIME[game_difficulty()], "the lowest crime of a crude hut")
}

function check_death(station : LawPost) {
    test_figures_update()
    check_law_death(station.send_walker(), CONSTABLE)
    station.send_walker()
}

[export]
function run_test() {
    let station = start_law_post(BuildingType.police_station, CONSTABLE, 6)
    check_service(station)
    check_law_walk(station)
    check_death(station)
}
