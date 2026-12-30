require tests/industry

[export]
function run_test() {
    check_animation_needs(BuildingType.weaponsmith, [Resource.copper])
}
