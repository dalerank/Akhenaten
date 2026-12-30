require tests/services

function create_hut(tile : int2; people : int) : int {
    let hut = create_building(BuildingType.house_crude_hut, tile)
    test_house_set_population(hut, people)
    return hut
}

function check_houses(zoo : int) {
    let keeper = send_zookeeper(zoo)
    let tile = figure_get_tile(keeper)
    let near = create_hut(tile + int2(0, 1), 10)
    let empty = create_hut(tile + int2(1, 2), 0)
    let far = create_hut(tile + int2(0, 4), 10)
    check_equal(test_figure_provide_service(keeper), 1, "houses served")
    check_equal(coverage_of(near, "zookeeper"), COVERED, "the zoo for a house near the zookeeper")
    check_equal(coverage_of(empty, "zookeeper"), 0, "the zoo for an empty house")
    check_equal(coverage_of(far, "zookeeper"), 0, "the zoo for a house 4 tiles away")
}

function check_fight(zoo : int) {
    let keeper = send_zookeeper(zoo)
    let tile = figure_get_tile(keeper)
    let robber = create_figure(FigureType.robber, tile)
    check_equal(test_figure_combat_attack_at(keeper, tile.x, tile.y), 1, "a zookeeper attacks a criminal")
    check_equal(test_figure_get_opponent_id(keeper), robber, "the opponent of the zookeeper")
    test_figure_action_perform(keeper)
    check(is_alive(keeper), "the zookeeper after a tick of the fight")
    check_equal(figure_get_action_state(keeper), int(KeeperAction.roaming), "the action of a fighting zookeeper")
    city_remove_figures(int(FigureType.robber))
}

function check_death(zoo : int) {
    let keeper = send_zookeeper(zoo)
    test_figure_kill(keeper)
    check_equal(test_figure_is_dying(keeper), 1, "a killed zookeeper dies")
    test_figure_action_perform_dying(keeper)
    check_equal(figure_get_anim_key(keeper), "death", "the animation of a dying zookeeper")
    for (_ in range(1000)) {
        test_figure_action_perform_dying(keeper)
    }
    check(!figure_is_valid(keeper), "the corpse is removed")
}

[export]
function run_test() {
    let zoo = open_zoo()
    check_houses(zoo)
    check_fight(zoo)
    check_death(zoo)
}
