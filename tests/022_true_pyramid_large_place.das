require tests/monuments

let POLISHING = 36

[export]
function run_test() {
    start_monument_city()
    let pyramid = place_monument(BuildingType.large_pyramid, map_center() - int2(10), 64)
    check_stages(pyramid, 42, fixed_array(0, 2, 12, 24, 35, 36, 40))
    check_finishes(pyramid)
    check_equal(monument_rating_for([BuildingType.large_pyramid]), 32, "the rating of a large pyramid")
    check_polishing(pyramid, POLISHING)
    check_survives_save(pyramid)
}
