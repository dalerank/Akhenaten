require tests/integral_test
require strings

// The info window of a building that needs laborers names how many it needs.

[export]
function run_test() {
    test_ensure_city_session()
    for (kind in fixed_array(BuildingType.pottery_workshop, BuildingType.firehouse, BuildingType.dock,
        BuildingType.granary, BuildingType.temple_osiris)) {
        let id = create_building(kind)
        let workers = int(building_at(id).max_workers)
        check(workers > 0, "{kind} needs workers")
        test_building_set_workers(id, workers)
        with_info_window(id) {
            let text = test_info_ui_text("workers_text")
            check(find(text, "{workers}") >= 0, "the window of {kind} names {workers} workers: {text}")
        }
    }
}
