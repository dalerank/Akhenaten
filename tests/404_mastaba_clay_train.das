require tests/pyramid_crews

[export]
function run_test() {
    var clay = start_clay_haul(false)
    set_feature(CLAY_DELIVERY, false)
    test_monument_add_resource(clay.mastaba, Resource.clay, LOAD)
    check_equal(test_monument_resource_pct(clay.mastaba, Resource.clay), 0, "the clay in the mastaba without the option")
    clay.send()
    for (_ in range(60)) {
        test_figures_update()
    }
    check_no_sleds("without the option")
    check_equal(goods_in(clay.yard, Resource.clay), 2 * LOAD, "the clay in the yard without the option")
    test_figure_kill(clay.laborer)

    set_feature(CLAY_DELIVERY, true)
    clay.haul()
    check_carries(last_sled(clay.laborer), Resource.clay)
    check_equal(goods_in(clay.yard, Resource.clay), LOAD, "the clay left in the yard")
    wait_for_delivery(clay.laborer)
    check_equal(test_monument_resource_pct(clay.mastaba, Resource.clay), 20, "the clay in the mastaba")
}
