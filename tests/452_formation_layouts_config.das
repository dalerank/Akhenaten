require tests/integral_test

// The places of figures in the 16 formation layouts of OG: the second place of each layout, two places of a herd, and the
// gaps of charioteers, twice those of infantry.

let SECOND_PLACES = fixed_array(
    int2(1, 0), int2(0, 1), int2(0, -1), int2(2, 0), int2(0, -2), int2(0, -1), int2(1, 0), int2(1, 0),
    int2(1, -1), int2(2, 1), int2(0, 0), int2(2, 0), int2(1, 0), int2(1, 0), int2(1, 0), int2(1, 0)
)

function unpack(place : int) : int2 {
    return int2(place >> 16, (place << 16) >> 16)
}

function place_of(layout : FormationLayout; index : int) : int2 {
    return unpack(test_formation_layout_position(int(layout), index))
}

function line_place_of(kind : FigureType) : int2 {
    return unpack(test_formation_figure_position(kind, int(FormationLayout.double_line_1), 2))
}

[export]
function run_test() {
    for (place, layout in SECOND_PLACES, count()) {
        check_equal(unpack(test_formation_layout_position(layout, 1)), place, "the second place of the layout {layout}")
    }
    check_equal(place_of(FormationLayout.herd, 11), int2(0, 3), "place 11 of a herd")
    check_equal(place_of(FormationLayout.herd, 15), int2(-3, 2), "place 15 of a herd")
    check_equal(line_place_of(FigureType.infantry).x, -1, "infantry in a double line")
    check_equal(line_place_of(FigureType.fcharioteer).x, -2, "charioteers in a double line")
}
