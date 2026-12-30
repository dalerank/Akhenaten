require tests/industry

[export]
function run_test() {
    check_animation_needs(BuildingType.weaver_workshop, [Resource.flax])
}
