require tests/tombs

function dispatch(resource : Resource; amount : int) : int {
    return scenario_burial_provisions_dispatch(int(resource), amount)
}

[export]
function run_test() {
    start_monument_city()
    test_burial_provisions_clear()
    check(test_burial_provisions_set(Resource.linen, 8), "the provisions want linen")
    check(test_burial_provisions_set(Resource.limestone, 32), "the provisions want limestone")
    check_equal(scenario_burial_provisions_count(), 2, "the goods of the provisions")
    check(!scenario_burial_provisions_complete(), "the provisions are not complete before the dispatch")
    check_equal(dispatch(Resource.linen, 4), -1, "the dispatch from an empty city")

    let yard = stock_yard(Resource.linen, 8, map_center())
    check(test_storage_yard_add_resource(yard, Resource.limestone, 32), "the yard takes limestone")
    check_equal(dispatch(Resource.linen, 3), 3, "the linen of the first dispatch")
    check_equal(linen_delivered(), 3, "the linen delivered")
    check_equal(scenario_burial_provisions_remaining(int(Resource.linen)), 5, "the linen still wanted")
    check_equal(dispatch(Resource.linen, 100), 5, "the linen of the last dispatch")
    check(!scenario_burial_provisions_complete(), "the provisions are not complete without limestone")
    check_equal(dispatch(Resource.limestone, 32), 32, "the limestone of the dispatch")
    check(scenario_burial_provisions_complete(), "the provisions are complete")
    check_equal(dispatch(Resource.linen, 1), -2, "a dispatch after the last one")
}
