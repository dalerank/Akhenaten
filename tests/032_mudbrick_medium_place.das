require tests/monuments

let POLISHING = 32

[export]
function run_test() {
    start_monument_city()
    let pyramid = place_monument(BuildingType.medium_mudbrick_pyramid, map_center() - int2(6), 36)
    check_stages(pyramid, 36, fixed_array(0, 2, 12, 24, 31, 32, 34))
    check_finishes(pyramid)
    check_polishing(pyramid, POLISHING)
    check_survives_save(pyramid)
}
