require tests/pyramid_crews

[export]
function run_test() {
    check_first_block(BuildingType.small_mastaba, int2(65, 68), 55, false)
}
