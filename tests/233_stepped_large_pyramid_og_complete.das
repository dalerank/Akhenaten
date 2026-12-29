require tests/monuments

[export]
function run_test() {
    start_monument_city()
    check_pyramid_completes(BuildingType.large_stepped_pyramid, map_center() - int2(8), 720, 4)
}
