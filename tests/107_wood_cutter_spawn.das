require tests/industry

let SINGLE = "gameplay_change_wood_cutter_single_gatherer"

function check_sent(yard, workers, want : int; what : string) {
    test_building_set_workers(yard, workers)
    map_trees_set_reachable(true)
    check_equal(send_lumberjacks(yard), want, "lumberjacks {what}")
}

[export]
function run_test() {
    set_feature(SINGLE, false)
    start_city()
    let yard = place_checked(BuildingType.wood_cutters)
    building_at(yard).has_road_access = true
    check_sent(yard, 8, 3, "of the full staff")
    check_sent(yard, 4, 2, "of half the staff")

    plant_tree(yard, 0)
    set_feature(SINGLE, true)
    check_sent(yard, 8, 1, "with one gatherer a yard")
    set_feature(SINGLE, false)
    add_goods(yard, Resource.timber, 500)
    check_sent(yard, 8, 0, "with 500 timber")
    building_at(yard).consume_resource(Resource.timber, building_at(yard).stored_resource(Resource.timber))
    check_sent(yard, 8, 3, "of the emptied yard")
}
