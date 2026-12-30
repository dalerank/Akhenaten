require tests/integral_test

struct Served {
    month : int
    year : int
    total : int
    active_months : int
}

function check_served(house : int; want : Served; what : string) {
    let got = building_at(house)
    check_equal(int(got.buildings_served_this_month), want.month, "buildings of the month after {what}")
    check_equal(int(got.buildings_served_this_year), want.year, "buildings of the year after {what}")
    check_equal(int(got.total_buildings_served), want.total, "all the buildings after {what}")
    check_equal(int(got.months_active), want.active_months, "active months after {what}")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    let house = test_building_place(BuildingType.firehouse)
    check_building_placed(house, BuildingType.firehouse)
    check_equal(building_at(house).overlay, Overlay.fire, "the overlay of a firehouse")

    building_at(house).buildings_served_this_month = 3
    test_building_call(house, "update_month")
    check_served(house, Served(year = 3, total = 3, active_months = 1), "a month with service")
    test_building_call(house, "update_month")
    check_served(house, Served(year = 3, total = 3, active_months = 1), "an idle month")
    test_building_call(house, "update_year")
    check_served(house, Served(total = 3, active_months = 1), "a year")
}
