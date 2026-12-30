require tests/pyramid_crews

let MOST_OUT = 4

[export]
function run_test() {
    start_monument_city()
    let camp = place_staffed(BuildingType.work_camp, map_center())
    let gate = map_center() - int2(1, 0)
    test_make_road(gate.x, gate.y)
    test_building_set_road_access(camp, gate.x, gate.y)
    test_building_set_workers(camp, 20)
    for (_ in range(40)) {
        building_at(camp).spawned_worker_this_month = false
        work_camp_spawn_laborer(*building_at(camp))
    }
    check_equal(test_count_figures(FigureType.laborer), MOST_OUT, "the laborers of the camp")
    var idle = 0
    for (id in range(1, 100)) {
        if (figure_at(id) != null && figure_at(id).figure_type == FigureType.laborer) {
            idle += in_action(id, Laborer.idle) ? 1 : 0
            check_equal(figure_at(id).home_building_id, camp, "the home of the laborer {id}")
        }
    }
    check_equal(idle, MOST_OUT, "the idle laborers")
}
