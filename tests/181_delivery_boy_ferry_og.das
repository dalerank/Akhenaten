require tests/integral_test

let ON_FERRY = 6
let WAITS_FOR_FERRY = 7
let RETURNING = 146
let ITEM = 0

function create_boy(bazaar, leader : int; tile : int2) : int {
    let boy = create_figure(FigureType.delivery_boy, tile)
    test_figure_set_home(boy, bazaar)
    test_figure_set_leading(boy, leader)
    test_figure_set_collecting_item(boy, ITEM)
    return boy
}

function check_seen(boy, seen : int; what : string) {
    check_equal(test_figure_is_visible(boy), seen, "the boy is seen {what}")
}

function check_leaves_first_tile(boy : int) {
    let first = figure_get_tile(boy)
    for (_ in range(30)) {
        let tile = figure_get_tile(boy)
        test_figure_action_perform(boy)
        if (tile != first) {
            break
        }
        check_seen(boy, 0, "on his first tile")
    }
    check_seen(boy, 1, "on his way")
}

[export]
function run_test() {
    test_ensure_city_session()
    set_feature("gameplay_change_delivery_boy_goes_to_market_alone", false)
    set_feature("gameplay_change_follower_runaway", false)
    let bazaar = create_building(BuildingType.bazaar)
    let tile = building_tile(bazaar)
    for (x in range(2, 5)) {
        map_terrain_add(tile + int2(x, 0), TERRAIN_ROAD)
    }
    test_update_road_network()
    let buyer = create_figure(FigureType.market_buyer, tile + int2(2, 0))
    test_figure_set_home(buyer, bazaar)
    let first = create_boy(bazaar, buyer, tile + int2(3, 0))
    let second = create_boy(bazaar, first, tile + int2(4, 0))

    test_figure_set_action(buyer, WAITS_FOR_FERRY)
    test_figure_action_perform(first)
    check_equal(figure_get_tile(first), tile + int2(3, 0), "the tile of the boy while the buyer waits for the ferry")
    check_seen(first, 1, "while the buyer waits for the ferry")

    test_figure_set_action(buyer, ON_FERRY)
    test_figure_action_perform(first)
    check_seen(first, 0, "on the ferry")

    test_figure_set_action(buyer, RETURNING)
    test_figure_set_visible(second, 1)
    test_figure_action_perform(second)
    check_seen(second, 0, "behind a boy who is not seen")

    test_figure_set_visible(first, 1)
    check_leaves_first_tile(second)
}
