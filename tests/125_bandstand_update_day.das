require tests/venues

function check_after_day(id, day, juggler, musician, shows : int) {
    test_building_update_day(id)
    let venue = building_at(id).entertainment()
    check_equal(venue.juggler_visited, juggler, "the days of the jugglers after day {day}")
    check_equal(venue.musician_visited, musician, "the days of the musicians after day {day}")
    check_equal(venue.num_shows, shows, "the shows after day {day}")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    let id = place_venue(BuildingType.bandstand, map_center() - int2(14), BANDSTAND_ROADS)

    var venue = building_at(id).entertainment()
    venue.juggler_visited = uint8(2)
    venue.musician_visited = uint8(1)
    venue.num_shows = uint8(0)
    check_after_day(id, 1, 1, 0, 2)
    check_after_day(id, 2, 0, 0, 1)
    check_after_day(id, 3, 0, 0, 0)
}
