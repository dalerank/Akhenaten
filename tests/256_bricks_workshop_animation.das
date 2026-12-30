require tests/industry

[export]
function run_test() {
    let materials = fixed_array(Resource.clay, Resource.straw)
    let workshop = check_animation_needs(BuildingType.bricks_workshop, [materials[0], materials[1]])
    for (material in materials) {
        building_at(workshop).consume_resource(material, LOAD)
    }
    check_day_stops_animation(workshop)
}
