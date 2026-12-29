require tests/tombs

[export]
function run_test() {
    start_monument_city()
    test_sentiment_set(10)
    let tomb = place_royal_tomb(BuildingType.small_royal_tomb, TOMB_SITE, 167)
    check_finishes(tomb)
    ask_for_linen(4, 4)
    check_theft(start_robber(tomb), theft_penalty())
    city_remove_figures(int(FigureType.tomb_rober))

    test_burial_provisions_force_dispatched(Resource.linen, 4)
    test_monument_set_funeral_done(tomb, 0)
    let procession = start_funeral(tomb)
    check_equal(test_funeral_target_tomb(procession), tomb, "the tomb in the data of the funeral")
}
