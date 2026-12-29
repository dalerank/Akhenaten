require tests/monuments

let MAUSOLEUM = BuildingType.mausoleum
let SECOND = int2(110, 30)
let BLOCKS = 4
let GROUND_LEVELLED = 4
let PART_WORK = 50

function work_at(part, worker : int) : int {
    return work_ticks() { return test_mausoleum_work(part, worker); }
}

function has_work(mausoleum : int; laborer, stonemason, carpenter : bool; when : string) {
    check_equal(test_mausoleum_has_work(mausoleum, FigureType.laborer) != 0, laborer, "work for a laborer {when}")
    check_equal(test_mausoleum_has_work(mausoleum, FigureType.stonemason) != 0, stonemason, "work for a stonemason {when}")
    check_equal(test_mausoleum_has_work(mausoleum, FigureType.carpenter) != 0, carpenter, "work for a carpenter {when}")
}

[export]
function run_test() {
    start_monument_city()
    stock_yard(Resource.sandstone, 300, int2(40, 60))
    check_second_site(MAUSOLEUM, SECOND)
    let mausoleum = place_monument(MAUSOLEUM, map_center(), 116)
    check_equal(test_yards_stored_staffed(Resource.sandstone), 60, "the sandstone after the mausoleum")
    let parts <- monument_parts(mausoleum)
    for (kind in range(BLOCKS)) {
        check_equal(test_mausoleum_part_kind(parts[kind]), kind, "the kind of the block {kind}")
    }
    let ground = parts[BLOCKS]
    check((test_mausoleum_part_kind(ground) & 0xff) >= BLOCKS, "the part after the blocks is ground")
    let gate = test_monument_access_point(mausoleum)
    check_not_equal(gate, building_tile(parts[0]), "the staging tile")
    stock_yard(Resource.sandstone, 300, int2(40, 80))
    check_no_second(MAUSOLEUM, SECOND)

    has_work(mausoleum, true, false, false, "on the untouched site")
    let laborer = create_figure(FigureType.laborer, gate)
    let first = test_mausoleum_find_work(laborer)
    check_equal(test_mausoleum_part_stage(first), 0, "the stage of the first part")
    check_equal(test_mausoleum_part_worker(first), laborer, "the laborer of the first part")
    check_equal(work_at(first, laborer), PART_WORK, "the ticks of the first part")
    check_equal(test_mausoleum_part_stage(first), 1, "the stage of the levelled part")
    check_equal(test_mausoleum_part_worker(first), 0, "the laborer of the levelled part")
    for (_ in range(length(parts))) {
        let part = test_mausoleum_find_work(laborer)
        if (part != 0) {
            check_equal(work_at(part, laborer), PART_WORK, "the ticks of the part {part}")
        }
    }
    check_equal(test_mausoleum_find_work(laborer), 0, "the ground left to a laborer")
    check((test_mausoleum_work_flags(mausoleum) & GROUND_LEVELLED) != 0, "the ground is levelled")
    has_work(mausoleum, false, true, false, "on the levelled ground")

    let mason = create_figure(FigureType.stonemason, gate)
    let wall = test_mausoleum_find_work(mason)
    check(wall != 0 && test_mausoleum_part_worker(wall) == mason, "the stonemason of the part {wall}")
    check_equal(work_at(wall, mason), PART_WORK, "the ticks of the stonemason")
    var begun = 0
    for (kind in range(BLOCKS)) {
        begun += test_mausoleum_part_stage(parts[kind]) != 0 ? 1 : 0
    }
    check(begun > 0, "the stonemason lays a block")

    check_survives_save(mausoleum)
    check_equal(test_mausoleum_part_stage(ground), 1, "the stage of the ground after the load")
    check((test_mausoleum_work_flags(mausoleum) & GROUND_LEVELLED) != 0, "the ground is levelled after the load")
    test_monument_set_phase(mausoleum, FINISHED)
    check_equal(test_monument_phase(mausoleum), FINISHED, "the stage of the finished mausoleum")
    check_equal(test_mausoleum_progress(mausoleum), 100, "the last progress")
}
