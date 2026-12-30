require tests/requests

let YEAR = -2850
let MONTH = 7
let DAY = 9
let TICK = 13
let TAG = 30701

function check_time(when : string) {
    check_equal(game_simtime_year(), YEAR, "the year {when}")
    check_equal(int(game_simtime_month()), MONTH, "the month {when}")
    check_equal(int(game_simtime_day()), DAY, "the day {when}")
    check_equal(int(game_simtime_tick()), TICK, "the tick {when}")
}

[export]
function run_test() {
    test_ensure_city_session()
    set_game_simtime_year(YEAR)
    set_game_simtime_month(uint(MONTH))
    set_game_simtime_day(uint(DAY))
    set_game_simtime_tick(uint(TICK))
    check_time("before the save")

    send_request(CityRequest(tag_id = TAG, resource = Resource.deben, amount = 20, months_initial = 14))
    let months = test_request_months_left(TAG)
    check(months > 0, "the request has {months} months left")

    save_and_load("278_full_width.svx")
    check_time("after the load")
    check_equal(test_request_months_left(TAG), months, "the months left for the request")
}
