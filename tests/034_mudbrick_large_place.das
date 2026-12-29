require tests/monuments

let POLISHING = 36

[export]
function run_test() {
    start_monument_city()
    let pyramid = place_monument(BuildingType.large_mudbrick_pyramid, map_center() - int2(8), 64)
    check_stages(pyramid, 41, fixed_array(0, 2, 12, 24, 35, 36, 39))
    check_finishes(pyramid)
    check_polishing(pyramid, POLISHING)
    check_survives_save(pyramid)
}
