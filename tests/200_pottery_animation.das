require tests/industry

[export]
function run_test() {
    let workshop = check_animation_needs(BuildingType.pottery_workshop, [Resource.clay])
    building_at(workshop).consume_resource(Resource.clay, LOAD)
    add_goods(workshop, Resource.pottery, LOAD)
    check(!animates(workshop), "pottery alone does not keep the potter working")
}
