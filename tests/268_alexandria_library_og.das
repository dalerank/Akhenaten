require tests/monuments

let LAST_PART = 24
let STARTED = 1
let LEVELLED = 2
let BUILDING = 3
let LABORER_WORK = 33
let WAIT_FOR_BLOCK = 19
let WORK = 9

[export]
function run_test() {
    start_monument_city()
    let library = place_only_library()
    check_equal(test_alexandria_library_stage(library), STARTED, "the first stage")
    for (part in range(LAST_PART)) {
        test_alexandria_library_set_part_stage(library, part, LEVELLED)
    }
    check_equal(test_alexandria_library_part_stage(library, LAST_PART), STARTED, "the stage of the last part")

    let last = monument_parts(library)[LAST_PART]
    let laborer = create_figure(FigureType.laborer, int2(42))
    test_figure_set_action(laborer, LABORER_WORK)
    check_equal(work_ticks() { return test_alexandria_library_work(last, laborer); }, 101, "the ticks of the last part")
    check_equal(test_alexandria_library_part_stage(library, LAST_PART), BUILDING, "the stage of the levelled last part")
    check_equal(test_alexandria_library_stage(library), BUILDING, "the stage of the levelled library")

    let mason = create_figure(FigureType.stonemason, int2(42))
    check(test_alexandria_library_check_work(library, mason, 1) != 0, "the library takes the stonemason")
    test_figure_set_action(mason, WAIT_FOR_BLOCK)
    for (_ in range(5)) {
        check_equal(test_alexandria_library_work(library, mason), 0, "the stonemason stays without blocks")
    }
    test_alexandria_library_deliver_material(library)
    check_equal(test_figure_get_action(mason), WAIT_FOR_BLOCK, "the stonemason after the first sled")
    test_alexandria_library_deliver_material(library)
    check_equal(test_figure_get_action(mason), WORK, "the stonemason after the second sled")

    check_survives_save(library)
    check_equal(test_alexandria_library_stage(library), BUILDING, "the stage after the load")
    finish_library(library)
}
