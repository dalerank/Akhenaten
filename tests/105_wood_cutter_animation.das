require tests/industry

[export]
function run_test() {
    start_city()
    let yard = place_checked(BuildingType.wood_cutters)
    test_building_set_workers(yard, 20)
    add_goods(yard, Resource.timber, 200)
    check(!animates(yard), "a full wood cutter stands")
    building_at(yard).consume_resource(Resource.timber, 150)
    check(animates(yard), "a wood cutter with room works")
}
