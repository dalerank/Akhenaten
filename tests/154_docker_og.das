require tests/integral_test

let GOODS = Resource.pottery
let DOUBLE_HAUL = "gameplay_change_dock_double_haul"

function check_haul(doubled : bool; amount : int) {
    set_feature(DOUBLE_HAUL, doubled)
    check_equal(docker_haul_amount(), amount, "the goods of a docker, double haul {doubled}")
}

function set_import_limit(amount : int) {
    test_city_set_trade(GOODS, int(TradeStatus.import), amount)
}

function check_import_loads() {
    let yard = create_building(BuildingType.storage_yard)
    check_equal(test_storage_yard_set_state(yard, GOODS, int(StorageState.accept)), 1, "the yard accepts pottery")
    let stored = test_yards_stored(GOODS)
    set_import_limit(10000)
    check_equal(docker_import_loads(yard, int(GOODS), 400), 4, "loads for an empty yard")
    set_import_limit(stored + 200)
    check_equal(docker_import_loads(yard, int(GOODS), 400), 2, "loads up to the import limit")

    set_import_limit(10000)
    check(test_storage_yard_add_resource(yard, GOODS, 350), "350 pottery in one room")
    check_equal(docker_import_loads(yard, int(GOODS), 3200), 28, "whole loads for 7 free rooms")
    check_equal(test_storage_yard_set_state(yard, GOODS, int(StorageState.refuse)), 1, "the yard refuses pottery")
    check_equal(docker_import_loads(yard, int(GOODS), 400), 0, "loads for a yard that refuses")
}

function check_ferry_actions(kind : FigureType; wait, ride, reroute : int) {
    let walker = create_figure(kind)
    for (action, step in fixed_array(wait, ride, reroute), count()) {
        check_equal(test_figure_ferry_action(walker, step), action, "the ferry action {step} of {kind}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    check_haul(false, 400)
    check_haul(true, 800)
    check_import_loads()
    check_ferry_actions(FigureType.docker, 11, 10, 0)
    check_ferry_actions(FigureType.cart_pusher, 7, 6, 8)
}
