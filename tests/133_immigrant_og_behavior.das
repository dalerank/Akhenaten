require tests/integral_test

function send_immigrant(house, people : int) : int {
    let immigrant = test_create_immigrant(house, people)
    check(immigrant != 0, "immigrants for the house {house}")
    return immigrant
}

[export]
function run_test() {
    test_ensure_city_session()
    let tile = map_center() - int2(10)
    let house = create_building(BuildingType.house_crude_hut, tile)
    for (x in range(-1, 2)) {
        map_terrain_add(tile + int2(x, -1), TERRAIN_ROAD)
    }
    test_update_road_network()
    building_at(house).has_road_access = true

    let immigrant = send_immigrant(house, 2)
    let wait = 10 + (test_building_map_random_7bit(house) & 127)
    check_equal(test_figure_get_wait_ticks(immigrant), wait, "the ticks an immigrant waits")
    test_figure_action_perform(immigrant)
    check_equal(test_figure_is_visible(immigrant), 0, "a waiting immigrant is seen")
    let action = test_figure_get_action(immigrant)
    check(action == int(ImmigrantAction.created) || action == int(CommonAction.recalculate), "waits, action {action}")

    test_figure_set_wait_ticks(immigrant, 0)
    test_figure_action_perform(immigrant)
    test_figure_update_animation(immigrant)
    check_equal(test_figure_get_action(immigrant), int(ImmigrantAction.arriving), "the action after the wait")
    check_equal(test_figure_cart_image_id(immigrant), 0, "the cart of an immigrant")

    let lost = send_immigrant(create_building(BuildingType.house_crude_hut, map_center() + int2(12)), 1)
    test_figure_set_wait_ticks(lost, 0)
    test_figure_action_perform(lost)
    check(!is_alive(lost), "no road to the house: the immigrant is gone")
}
