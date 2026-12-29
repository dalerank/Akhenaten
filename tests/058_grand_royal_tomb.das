require tests/tombs

[export]
function run_test() {
    check_royal_tomb(BuildingType.grand_royal_tomb, TOMB_SITE + int2(40, 0), 513, 124, 44)
}
