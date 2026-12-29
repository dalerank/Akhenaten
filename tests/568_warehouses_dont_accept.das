require tests/integral_test

// A new storage yard accepts a good in OG and refuses it with gameplay_change_warehouses_dont_accept.

function new_yard_state(dont_accept : bool) : StorageState {
    set_feature("gameplay_change_warehouses_dont_accept", dont_accept)
    let yard = test_building_place(BuildingType.storage_yard)
    check_building_placed(yard, BuildingType.storage_yard)
    return building_at(yard).storage_state(int(Resource.pottery))
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    city_resource_set_produce(int(Resource.pottery), true)
    check(resource_available(Resource.pottery), "the city has pottery")

    check_equal(new_yard_state(false), StorageState.accept, "pottery in a new yard in OG")
    check_equal(new_yard_state(true), StorageState.refuse, "pottery in a new yard with the feature")
}
