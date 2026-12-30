require tests/integral_test

let GOODS = fixed_array(Resource.pottery, Resource.bricks)
let ORDERS = fixed_array(StorageState.get, StorageState.refuse)
let ALL_EMPTY = fixed_array(StorageState.empty, StorageState.empty)
let ALL_REFUSED = fixed_array(StorageState.refuse, StorageState.refuse)

function check_yard(yard : int; empties_all : bool; orders : StorageState[2]; what : string) {
    check_equal(building_at(yard).empties_all, empties_all, "the yard empties all {what}")
    for (goods, order in GOODS, orders) {
        check_equal(building_at(yard).storage_state(int(goods)), order, "the order for {goods} {what}")
    }
}

function give_orders(yard : int) {
    for (goods, order in GOODS, ORDERS) {
        for (_ in range(8)) {
            if (building_at(yard).storage_state(int(goods)) != order) {
                building_at(yard).storage_cycle(goods)
            }
        }
    }
    check_yard(yard, false, ORDERS, "with orders of its own")
}

function start_emptying(yard : int) {
    building_at(yard).storage_toggle_empty_all()
    check_yard(yard, true, ALL_EMPTY, "while it empties")
}

[export]
function run_test() {
    test_ensure_city_session()
    let yard = create_building(BuildingType.storage_yard)
    give_orders(yard)
    start_emptying(yard)
    building_at(yard).storage_toggle_empty_all()
    check_yard(yard, false, ORDERS, "after the emptying is stopped")

    start_emptying(yard)
    building_at(yard).storage_cycle(GOODS[0])
    check_yard(yard, false, fixed_array(StorageState.refuse, StorageState.empty), "after another order")

    give_orders(yard)
    start_emptying(yard)
    building_at(yard).storage_accept_none()
    check_yard(yard, false, ALL_REFUSED, "that accepts nothing")

    give_orders(yard)
    start_emptying(yard)
    save_and_load("test_462")
    check_yard(yard, true, ALL_EMPTY, "after a load")
    building_at(yard).storage_toggle_empty_all()
    check_yard(yard, false, ORDERS, "after a load, the emptying is stopped")
}
