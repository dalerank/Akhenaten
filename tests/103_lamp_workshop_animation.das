require tests/industry

[export]
function run_test() {
    check_animation_needs(BuildingType.lamp_workshop, [Resource.oil, Resource.pottery])
}
