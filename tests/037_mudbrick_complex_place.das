require tests/monuments

let PARTS = 100
let STAGES = 42

[export]
function run_test() {
    start_monument_city()
    let causeway = Causeway(complex = map_center() - int2(10), length = 12, water = 4)
    causeway.prepare()
    let pyramid = place_monument(BuildingType.mudbrick_pyramid_complex, causeway.complex, PARTS)
    test_camera_center_building(pyramid)
    causeway.check_built(pyramid)
    check_stages(pyramid, STAGES, fixed_array(0, 2, 24, 35, 36))
    check_equal(building_at(pyramid).monument_material_pct, 100, "polishing needs no material")
    check_stage(pyramid, 40)
    check_finishes(pyramid)

    let grand_causeway = Causeway(complex = map_center() + int2(-10, 24))
    grand_causeway.prepare()
    let grand = place_monument(BuildingType.grand_mudbrick_pyramid_complex, grand_causeway.complex, PARTS)
    check_equal(building_at(grand).monument_stages, STAGES, "the stages of the grand complex")
}
