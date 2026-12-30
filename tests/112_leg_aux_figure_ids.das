require tests/integral_test

[export]
function run_test() {
    check_equal(int(FigureType.archer), 11, "the type of archers")
    check_equal(int(FigureType.infantry), 12, "the type of infantry")
    check_equal(int(FigureType.fcharioteer), 13, "the type of charioteers")
}
