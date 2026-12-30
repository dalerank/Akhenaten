require tests/services

let ROAM_TICKS = 512

function check_roams(zoo : int) {
    let keeper = send_zookeeper(zoo)
    var returning_at = 0
    for (tick in range(1, 3001)) {
        if (figure_is_valid(keeper)) {
            let action = figure_get_action_state(keeper)
            if (action == int(KeeperAction.returning)) {
                returning_at = returning_at == 0 ? tick - 1 : returning_at
            } elif (action != int(KeeperAction.roaming)) {
                check(false, "a zookeeper only roams and returns, action {action}")
            }
            test_figure_action_perform(keeper)
        }
    }
    check_equal(returning_at, ROAM_TICKS, "the ticks a zookeeper roams")
    check(!figure_is_valid(keeper), "the zookeeper is gone at the zoo")
}

function check_goes_to_zoo(zoo : int) {
    let keeper = send_zookeeper(zoo)
    test_figure_set_action(keeper, int(KeeperAction.created))
    test_figure_set_wait_ticks(keeper, 1)
    var goes_to_zoo = false
    for (_ in range(4000)) {
        if (figure_is_valid(keeper)) {
            test_figure_action_perform(keeper)
            goes_to_zoo = goes_to_zoo || figure_get_action_state(keeper) == int(KeeperAction.going_to_zoo)
        }
    }
    check(goes_to_zoo, "a new zookeeper goes to the closest zoo")
    check(!figure_is_valid(keeper), "the zookeeper is gone in the zoo")
}

[export]
function run_test() {
    check_equal(test_figure_type_category(ZOO.walker), int(FigureCategory.armed), "the category of zookeepers")
    check_equal(test_figure_type_max_roam(ZOO.walker), ROAM_TICKS, "the walk of zookeepers")
    let zoo = open_zoo()
    check_roams(zoo)
    check_goes_to_zoo(zoo)
}
