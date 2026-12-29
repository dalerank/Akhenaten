require tests/monuments

[export]
function run_test() {
    start_monument_city()
    let site = map_center() - int2(10)
    Causeway(complex = site, length = 12, water = 4).prepare()
    check_pyramid_completes(BuildingType.grand_stepped_pyramid_complex, site, 1320, 5)
}
