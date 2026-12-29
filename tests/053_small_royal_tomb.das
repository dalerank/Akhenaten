require tests/tombs

[export]
function run_test() {
    check_royal_tomb(BuildingType.small_royal_tomb, TOMB_SITE + int2(30, 0), 167, 36, 13)
}
