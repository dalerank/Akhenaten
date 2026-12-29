require tests/monuments

[export]
function run_test() {
    start_monument_city()
    check_pyramid_completes(BuildingType.medium_stepped_pyramid, map_center() - int2(6), 336, 3)
}
