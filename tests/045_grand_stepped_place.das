require tests/monuments

let GRAND = BuildingType.grand_stepped_pyramid_complex

[export]
function run_test() {
    start_monument_city()
    let south = Causeway(complex = int2(40), side = Side.south)
    south.prepare()
    check_not_equal(test_placement(GRAND, south.complex), CAN_PLACE, "a grand complex with water in the south")

    let east = Causeway(complex = int2(70, 40))
    east.prepare()
    let pyramid = place_monument(GRAND, east.complex, 100)
    east.check_built(pyramid)
    check_equal(building_at(pyramid).monument_stages, 37, "the stages of the grand complex")
}
