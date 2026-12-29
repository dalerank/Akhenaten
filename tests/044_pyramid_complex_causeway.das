require tests/monuments

let PLAIN = BuildingType.stepped_pyramid_complex
let GRAND = BuildingType.grand_pyramid_complex

[export]
function run_test() {
    start_monument_city()
    let south = Causeway(complex = int2(40), side = Side.south)
    south.prepare()
    check_not_equal(test_placement(GRAND, south.complex), CAN_PLACE, "a grand complex with water in the south")
    check_equal(test_placement(PLAIN, south.complex), CAN_PLACE, "a plain complex with water in the south")
    let pyramid = place_monument(PLAIN, south.complex, 100)
    south.check_built(pyramid)
    for (side in fixed_array(Side.north, Side.east, Side.west)) {
        check_equal(Causeway(complex = south.complex, side = side).built(pyramid), 0, "the causeway to the {side}")
    }

    let east = Causeway(complex = int2(70, 40))
    east.prepare()
    check_equal(test_placement(GRAND, east.complex), CAN_PLACE, "a grand complex with water in the east")
}
