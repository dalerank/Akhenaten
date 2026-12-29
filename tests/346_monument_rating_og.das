require tests/integral_test

// OG monument rating (city/monument_rating.c): trunc(6.32 * sqrt(points) + 0.5), one less while a monument is
// unfinished, with OG monument_defs weights and a burial goods share (32 loads of a material or 16 of goods per
// point). Only the monuments that took a scenario slot count (OG monument_register): a carried-over or extra
// monument adds nothing and, unfinished, costs no point.

// On asks for 8 loads of three goods and 32 of two materials.
let ON_BURIAL_GOODS = 8 / 16 * 3 + 32 / 32 * 2
let FINISHED = -1

function check_rating(points : int; unfinished : bool; want : int) {
    check_equal(monument_rating_of(points, unfinished), want, "the rating of {points} points, unfinished {unfinished}")
}

function check_weight(points, want : int; what : string) {
    check_equal(monument_rating_of(points, false), want, "the rating of {what}, {points} points")
}

[export]
function run_test() {
    test_ensure_city_session()
    check_rating(0, false, 0)
    check_rating(1, false, 6)
    check_rating(2, false, 9)
    check_rating(2, true, 8)
    check_rating(3, false, 11)
    check_rating(4, false, 13)
    check_rating(8, false, 18)
    check_rating(39, false, 39)
    check_rating(250, false, 100)
    check_rating(0, true, 0)

    let mastaba = monument_weight(BuildingType.small_mastaba)
    let stepped = monument_weight(BuildingType.small_stepped_pyramid)
    let complex = monument_weight(BuildingType.stepped_pyramid_complex)
    check_weight(monument_weight(BuildingType.small_obelisk), 6, "a small obelisk")
    check_weight(mastaba, 9, "a small mastaba")
    check_weight(3 * mastaba + ON_BURIAL_GOODS, 18, "three small mastabas and the burial goods of On")
    check_weight(stepped + complex, 39, "the small stepped pyramid and the complex of Meidum")
    check_weight(monument_weight(BuildingType.sun_temple), 13, "a sun temple")
    check_weight(monument_weight(BuildingType.small_royal_tomb), 13, "a small royal tomb")
    check_weight(monument_weight(BuildingType.medium_royal_tomb), 22, "a medium royal tomb")

    let slots = monument_slots()
    test_monument_slots([BuildingType.small_obelisk])
    let carried = create_building(BuildingType.small_obelisk, int2(20, 20))
    let built = create_building(BuildingType.small_obelisk, int2(40, 40))
    let extra = create_building(BuildingType.sun_temple, int2(60, 60))
    check(carried < built, "the carried-over obelisk {carried} comes before the built one {built}")
    test_monument_set_preexisting(carried, 1)
    test_monument_set_phase(carried, 1)
    test_monument_set_phase(built, FINISHED)
    test_monument_set_phase(extra, 1)
    check_equal(monument_rating(), 6, "the rating of the city")
    check_equal(monument_goal_building(0), built, "the monument of the slot")
    set_monument_slots(slots)
}
