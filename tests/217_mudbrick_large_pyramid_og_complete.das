require tests/monuments

[export]
function run_test() {
    start_monument_city()
    check_pyramid_completes(BuildingType.large_mudbrick_pyramid, map_center() - int2(8), 1104, 4)
}
