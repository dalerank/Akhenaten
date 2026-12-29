require tests/animals

// OG figure_hunter_action: a hunter without prey walks home and does not decide anew every frame.

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    let lodge = create_building(BuildingType.hunting_lodge, int2(20, 20))
    let hunter = create_figure(FigureType.ostrich_hunter, int2(22, 20))
    test_figure_set_home(hunter, lodge)
    let decides = int(OstrichHunterAction.recalculate)
    test_figure_set_action(hunter, decides)

    var decisions = 0
    var goes_home = false
    var last = decides
    for (_ in range(40)) {
        test_pump_frames(1)
        let alive = figure_is_valid(hunter)
        let action = alive ? figure_get_action_state(hunter) : last
        goes_home ||= !alive || action == int(OstrichHunterAction.return_home)
        if (action != last && (action == decides || last == decides)) {
            decisions++
        }
        last = action
    }
    check(decisions <= 20, "not more than 20 changes of the decision, {decisions}")
    check(goes_home, "the hunter goes home")
}
