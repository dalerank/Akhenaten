require tests/integral_test

// The numbers of the charioteers and of their formations in OG and in its saves.

[export]
function run_test() {
    check_equal(int(FigureType.fcharioteer), 13, "the type of charioteers")
    check_equal(int(FormationLayout.charge), 15, "the layout after a charge")
    check_equal(int(FormationLayout.column), 0, "the column")
}
