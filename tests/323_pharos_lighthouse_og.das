require tests/monuments

let LIGHTHOUSE = BuildingType.pharos_lighthouse
let TOWER = 6
let LAND_PART = int2(2, 6)
let WAIT_FOR_BLOCK = 19
let WORK = 9
let STONEMASON_WORK = fixed_array(400, 400, 410, 600, 355, 500, 500, 500, 400)
let CARPENTER_WORK = fixed_array(0, 0, 300, 350, 600, 500, 500, 500, 0)
let STAGE_TEXTS = fixed_array(133, 134, 135, 135, 136, 137, 137, 138, 139)

function lay_rock(tile : int2) {
    for (y in range(TOWER)) {
        for (x in range(TOWER)) {
            map_terrain_add(tile + int2(x, y), TERRAIN_ROCK)
        }
    }
}

function fits(tile : int2) : bool {
    return test_lighthouse_site_fits(tile.x, tile.y) != 0
}

function check_site(tile : int2) {
    check(fits(tile), "a rock for the tower")
    let hole = tile + int2(3)
    map_terrain_remove(hole, TERRAIN_ROCK)
    check(!fits(tile), "a hole in the rock")
    map_terrain_add(hole, TERRAIN_ROCK)
    map_terrain_add(tile + LAND_PART, TERRAIN_TREE)
    check(!fits(tile), "a tree on the land part")
    map_terrain_remove(tile + LAND_PART, TERRAIN_TREE)
}

function check_stage_table(lighthouse : int) {
    var spots = ""
    for (stonemason, carpenter, text, stage in STONEMASON_WORK, CARPENTER_WORK, STAGE_TEXTS, count()) {
        test_lighthouse_set_stage(lighthouse, stage)
        check_equal(test_lighthouse_spot_work(lighthouse, FigureType.stonemason), stonemason, "the stonemason of the stage {stage}")
        check_equal(test_lighthouse_spot_work(lighthouse, FigureType.carpenter), carpenter, "the carpenter of the stage {stage}")
        check_equal(test_lighthouse_stage_text(lighthouse), text, "the text of the stage {stage}")
        spots += "{stage > 0 ? ";" : ""}{stage}:{int(FigureType.stonemason)}:{stonemason}"
        spots += carpenter > 0 ? ";{stage}:{int(FigureType.carpenter)}:{carpenter}" : ""
    }
    check_equal(string(test_lighthouse_spots(lighthouse)), spots, "the work of all stages")
    test_lighthouse_set_stage(lighthouse, 0)
}

function check_art(lighthouse : int) {
    if (!has_art(lighthouse)) {
        return
    }
    var before = 0
    for (stage in range(length(STAGE_TEXTS) + 1)) {
        test_lighthouse_set_stage(lighthouse, stage)
        let image = test_building_current_image(lighthouse)
        check(image > 0 && image != before, "the image of the stage {stage}")
        before = image
    }
}

[export]
function run_test() {
    start_monument_city()
    let tile = map_center() - int2(3)
    lay_rock(tile)
    check_site(tile)
    let lighthouse = place_free_monument(LIGHTHOUSE, tile, 2)
    check_equal(building_tile(lighthouse), tile, "the tile of the tower")
    let land = monument_parts(lighthouse)[1]
    check_equal(building_type(land), int(LIGHTHOUSE), "the type of the land part")
    check_equal(building_tile(land), tile + LAND_PART, "the tile of the land part")
    check(!map_terrain_is(tile + int2(1), TERRAIN_ROCK), "the rock gives way to the tower")
    let second = tile + int2(10, 0)
    lay_rock(second)
    check(fits(second), "the second site")
    check_no_second(LIGHTHOUSE, second)

    check_equal(test_lighthouse_stage(lighthouse), 0, "the first stage")
    check_equal(test_lighthouse_percent(lighthouse), 10, "the first progress")
    check_stage_table(lighthouse)
    check_equal(test_lighthouse_stage(lighthouse), 0, "back at the first stage")
    check_equal(test_lighthouse_spot_work(lighthouse, FigureType.stonemason), 400, "the work back at the first stage")

    let gate = tile + int2(2, 7)
    let mason = create_figure(FigureType.stonemason, gate)
    let early_carpenter = create_figure(FigureType.carpenter, gate)
    test_figure_set_action(mason, WAIT_FOR_BLOCK)
    check_equal(test_lighthouse_assign(lighthouse, mason), 1, "the tower takes the stonemason")
    check_equal(test_lighthouse_assign(lighthouse, early_carpenter), 0, "the tower takes a second worker")
    check_equal(test_lighthouse_mason_waiting(lighthouse), mason, "the stonemason that waits for blocks")
    for (starts in fixed_array(0, 0, 1)) {
        check_equal(test_lighthouse_sled(lighthouse, mason), starts, "the third sled starts the stonemason")
    }
    check_equal(test_figure_get_action(mason), WORK, "the stonemason after the sleds")
    check_equal(work_ticks() { return test_lighthouse_work(lighthouse, mason); }, 400, "the ticks of the first stage")
    check_equal(test_lighthouse_stage(lighthouse), 1, "the stage after the stonemason")

    test_lighthouse_set_stage(lighthouse, 2)
    check_equal(work_ticks() { return test_lighthouse_work(lighthouse, mason); }, 410, "the ticks of the stonemason")
    check_equal(test_lighthouse_stage(lighthouse), 2, "the stage with one spot left")
    for (_ in range(100)) {
        test_lighthouse_work(lighthouse, early_carpenter)
    }
    check_survives_save(lighthouse)
    check_equal(test_lighthouse_spot_work(lighthouse, FigureType.carpenter), 200, "the work of the carpenter after the load")
    check_equal(test_lighthouse_spot_work(lighthouse, FigureType.stonemason), 0, "the work of the stonemason after the load")
    let carpenter = create_figure(FigureType.carpenter, gate)
    check_equal(work_ticks() { return test_lighthouse_work(lighthouse, carpenter); }, 200, "the ticks of the carpenter")
    check_equal(test_lighthouse_stage(lighthouse), 3, "the stage after both spots")
    check_art(lighthouse)

    test_lighthouse_set_stage(lighthouse, 8)
    let last_mason = create_figure(FigureType.stonemason, gate)
    check_equal(work_ticks() { return test_lighthouse_work(lighthouse, last_mason); }, 400, "the ticks of the last stage")
    check_equal(test_monument_phase(lighthouse), FINISHED, "the stage of the finished lighthouse")
    check_equal(test_lighthouse_percent(lighthouse), 100, "the last progress")
    check_equal(test_lighthouse_assign(lighthouse, create_figure(FigureType.stonemason, gate)), 0, "a worker at the finished lighthouse")
    check_info_window(lighthouse)
}
