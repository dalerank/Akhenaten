require tests/monuments

[export]
function run_test() {
    start_monument_city()
    let causeway = Causeway(complex = map_center() - int2(10))
    causeway.prepare()
    let pyramid = place_monument(BuildingType.pyramid_complex, causeway.complex, 100)
    causeway.check_built(pyramid)
    check_stages(pyramid, 42, fixed_array(0, 2, 24, 35, 36, 40))
    check_finishes(pyramid)
    check_polishing(pyramid, 36)
}
