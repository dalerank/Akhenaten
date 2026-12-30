require tests/pyramid_crews

[export]
function run_test() {
    start_monument_city()
    let mastaba = place_monument(BuildingType.small_mastaba, CREW_SITE, 10)
    test_monument_set_phase(mastaba, BLOCK_PHASE)
    test_monument_add_resource(mastaba, Resource.bricks, 100)
    check(test_monument_resource_pct(mastaba, Resource.bricks) > 0, "the mastaba needs bricks")
    let yard = stock_yard(Resource.bricks, 2 * LOAD, CREW_SITE + int2(14, 0))
    for (_ in range(20)) {
        test_building_spawn_figure(yard)
        test_figures_update()
    }
    check_no_sleds("of a storage yard")
    check_equal(goods_in(yard, Resource.bricks), 2 * LOAD, "the bricks in the yard")
}
