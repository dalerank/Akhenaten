require tests/integral_test

// Places a brewery by the build planner (the path of a player's click). RESOURCE_WATER is a pseudo resource: it is
// read by the common getter of stored resources.

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    let brewery = test_building_place(BuildingType.brewery_workshop)
    if (check_building_placed(brewery, BuildingType.brewery_workshop)) {
        check_equal(building_at(brewery).stored_resource(Resource.water), 0, "water in a new brewery")
    }
}
