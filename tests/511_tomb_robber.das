require tests/tombs

let MASTABA = BuildingType.small_mastaba
let CAUGHT = 124
let SEALED_TOMB_PENALTY = 25

function remove_robbers() {
    city_remove_figures(int(FigureType.tomb_rober))
}

function check_wave() {
    test_burial_provisions_force_dispatched(Resource.linen, 4)
    let messages = count_messages("crime_wave")
    let robber = send_tomb_robbers(2)
    test_process_events()
    check(figure_is_valid(robber), "a wave of robbers comes")
    check_equal(test_count_figures(FigureType.tomb_rober), 2, "the robbers of the wave")
    check_equal(count_messages("crime_wave"), messages + 1, "the messages about the wave")

    test_burial_provisions_force_dispatched(Resource.linen, 4)
    check(catch_tomb_robber(robber, true), "the robber is caught")
    check_equal(test_figure_get_action(robber), CAUGHT, "the action of the caught robber")
    test_figure_action_perform(robber)
    check_equal(test_count_figures(FigureType.tomb_rober), 1, "the robbers after the arrest")
    check_equal(linen_delivered(), 4, "the linen after the arrest")
    remove_robbers()
}

function check_sealed_tomb(tomb : int) {
    test_monument_set_preexisting(tomb, 1)
    check_equal(test_monument_is_preexisting(tomb), 1, "the tomb is of the last mission")
    ask_for_linen(8, 4)
    let robber = start_robber(tomb)
    test_kingdom_set_rating(50)
    check(plunder_tomb(robber), "the robber plunders the sealed tomb")
    check_equal(linen_delivered(), 4, "the linen after the theft from the sealed tomb")
    check_equal(test_kingdom_rating(), 50 - SEALED_TOMB_PENALTY, "the kingdom rating after the theft from the sealed tomb")
    remove_robbers()
}

[export]
function run_test() {
    set_feature(REMAKE_ROBBERS, false)
    start_monument_city()
    test_sentiment_set(10)
    test_burial_provisions_clear()
    check_equal(send_tomb_robber(true), 0, "a robber without provisions")
    ask_for_linen(8, 4)
    check_equal(send_tomb_robber(true), 0, "a robber without a tomb")
    let tomb = place_finished(MASTABA, map_center() - int2(5, 2))
    ask_for_linen(8, 0)
    check_equal(send_tomb_robber(true), 0, "a robber with a tomb and without provisions")

    ask_for_linen(8, 4)
    check_theft(start_robber(tomb), theft_penalty())
    check_equal(test_monument_funeral_done(tomb), 0, "the funeral of the robbed tomb")
    remove_robbers()

    set_feature(REMAKE_ROBBERS, true)
    check_wave()
    check_sealed_tomb(tomb)

    let stocked = place_finished(MASTABA, map_center() + int2(8, -2))
    ask_for_linen(8, 0)
    check_equal(test_monument_add_burial_stock(stocked, Resource.linen, 3), 3, "the linen for the second tomb")
    check(plunder_tomb(start_robber(stocked)), "the robber plunders the second tomb")
    check_equal(test_monument_burial_stock(stocked, Resource.linen), 2, "the linen left in the second tomb")
}
