require tests/animals

// A lodge with half of its workers waits 10 days after each hunter, the wait starts from 0.

let HALF_OF_WORKERS = 3
let DAYS = 10

function check_spawn(lodge, days_waited, hunters, days_after : int; what : string) {
    test_building_set_figure_spawn_delay(lodge, days_waited)
    check_equal(test_hunting_lodge_spawn_figure(lodge), hunters, "{what}: new hunters")
    check_equal(test_building_figure_spawn_delay(lodge), days_after, "{what}: the days of the wait")
}

[export]
function run_test() {
    test_reload_city_session()
    let lodge = place_hunting_lodge()
    test_building_set_workers(lodge, HALF_OF_WORKERS)
    let hunters = count_hunters()
    check_spawn(lodge, DAYS - 2, 0, DAYS - 1, "the day before the last")
    check_spawn(lodge, DAYS - 1, 1, 0, "the last day of the wait")
    check_spawn(lodge, 0, 0, 1, "the day after a hunter")
    check_spawn(lodge, DAYS - 1, 1, 0, "the last day of the second wait")
    check_equal(count_hunters(), hunters + 2, "the hunters of the city")
}
