require tests/tombs

[export]
function run_test() {
    check_royal_tomb(BuildingType.medium_royal_tomb, TOMB_SITE + int2(30, 0), 158, 40, 22)
}
