require tests/integral_test

let RUNAWAY = 132

function lose_head(tile : int2) : int {
    let head = create_figure(FigureType.trade_caravan, tile)
    let donkey = create_figure(FigureType.trade_caravan_donkey, tile + int2(1, 0))
    test_figure_set_leading(donkey, head)
    test_figure_kill(head)
    test_figure_action_perform(donkey)
    return donkey
}

[export]
function run_test() {
    test_ensure_city_session()
    set_feature("gameplay_change_follower_runaway", false)
    let og = lose_head(map_center())
    check(!figure_is_valid(og) || !is_alive(og), "OG: the donkey dies with the head")

    set_feature("gameplay_change_follower_runaway", true)
    let donkey = lose_head(map_center() + int2(0, 2))
    check(figure_is_valid(donkey) && is_alive(donkey), "the donkey lives on")
    check_equal(figure_get_action_state(donkey), RUNAWAY, "the action of the donkey")
}
