require tests/pyramid_crews

let REST = 42

[export]
function run_test() {
    start_monument_city()
    let camp = place_staffed(BuildingType.work_camp, map_center())
    let laborer = create_laborer(camp, map_center())
    test_figure_set_action(laborer, int(Laborer.delivered))
    test_figure_set_wait_ticks(laborer, REST - 1)
    test_figure_action_perform(laborer)
    check_action(laborer, Laborer.delivered, "one tick before the end of the rest")
    test_figure_action_perform(laborer)
    check_action(laborer, Laborer.idle, "after the rest")
}
