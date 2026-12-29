require tests/integral_test

// Fleet advisor (OG advisors_fleet.c): OG advisor numbering (advisors.h), the fleet window, and the kingdom-service
// toggle of a warship, which refuses while no troop request waits (OG default: not in service).

let WARSHIP = FigureType.warship
let NO_TROOPS_NEEDED = 40
let og_advisors = fixed_array(Advisor.none, Advisor.labor, Advisor.military, Advisor.fleet, Advisor.kingdom,
    Advisor.ratings, Advisor.trade, Advisor.population, Advisor.health, Advisor.education, Advisor.entertainment,
    Advisor.religion, Advisor.financial, Advisor.chief, Advisor.monuments)

[export]
function run_test() {
    for (advisor, id in og_advisors, count()) {
        check_equal(int(advisor), id, "the OG id of {advisor}")
    }
    check(int(Advisor.water) > int(Advisor.monuments), "remake-only advisors come after the OG ones")

    test_ensure_city_session()
    city_set_advisor_available(int(Advisor.military), 1)
    city_set_advisor_available(int(Advisor.fleet), 1)
    city_remove_figures(int(WARSHIP))
    check(open_advisor_window(int(Advisor.fleet)), "the fleet advisor opens")
    test_pump_frames(5)
    check(ui_window_is("advisor_fleet_window"), "the fleet window is the current one")
    check_equal(game_last_advisor(), Advisor.fleet, "the last advisor")
    check_equal(fleet_total_warships(), 0, "warships without a fleet")
    check(!fleet_any_in_service(), "nothing in service without a fleet")

    let ship = create_figure(WARSHIP, int2(10, 10))
    test_pump_frames(2)
    check_equal(fleet_total_warships(), 1, "warships")
    check_equal(fleet_ship_id(1), ship, "the first warship")
    check(fleet_ship_free(1), "the warship is free")
    check(!fleet_ship_in_service(1), "the warship is not in service")
    check(!fleet_requested_by_sea(), "no request waits for ships")

    check_equal(fleet_ship_toggle_service(1), NO_TROOPS_NEEDED, "the popup of the refused toggle")
    check(!fleet_ship_in_service(1), "the warship stays out of service")
    check_equal(fleet_dispatch_now(), 0, "ships sent")

    city_remove_figures(int(WARSHIP))
    ui_window_city_show()
    test_pump_frames(2)
}
