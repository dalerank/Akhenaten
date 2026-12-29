require tests/tombs

let CHAMBER_WORK = fixed_array(400, 600, 700, 600, 600, 600, 600, 200, 400)
let CUTTING = 1
let CLAY = 2
let PAINT = 3
let DONE = 4
let LOAD = 100

function send_worker(tomb : int; trade : FigureType) : bool {
    let part = site_for(trade)
    if (part < 0) {
        return false
    }
    let stage = part_stage(tomb, part)
    let worker = test_royal_tomb_attach_worker(tomb, trade)
    check(worker != 0 && part_worker(tomb, part) == worker, "the worker of the chamber {part}")
    check_equal(trade == FigureType.stonemason, stage == CUTTING, "the trade for the stage {stage} of the chamber {part}")
    check_equal(test_royal_tomb_work(worker, FULL_LAMPS), CHAMBER_WORK[part], "the ticks of the chamber {part}")
    check_equal(part_stage(tomb, part), stage + 1, "the stage of the chamber {part} after the worker")
    return true
}

function send_artisan(tomb, guild : int; material, other : Resource; stage : int) {
    stock_guild(guild, int(building_at(guild).max_workers), LOAD, LOAD)
    check_equal(part_stage(tomb, 0), stage, "the stage of the first chamber before the artisan")
    test_building_spawn_figure(guild)
    building_at(guild).has_road_access = false
    let artisan = guild_artisan(guild)
    check(artisan != 0 && part_worker(tomb, 0) == artisan, "the guild sends an artisan to the first chamber")
    check_equal(test_figure_resource(artisan), int(material), "the material of the artisan")
    check_equal(building_at(guild).stored_resource(material), 0, "{material} left in the guild")
    check_equal(building_at(guild).stored_resource(other), LOAD, "{other} left in the guild")
    check_equal(test_royal_tomb_work(artisan, FULL_LAMPS), CHAMBER_WORK[0], "the ticks of the artisan")
    check_equal(part_stage(tomb, 0), stage + 1, "the stage of the first chamber after the artisan")
}

[export]
function run_test() {
    start_monument_city()
    let tomb = place_royal_tomb(BuildingType.small_royal_tomb, TOMB_SITE, 167)
    check_equal(test_royal_tomb_chambers(tomb), length(CHAMBER_WORK), "the chambers of the tomb")
    check_equal(part_stage(tomb, 0), CUTTING, "the stage of the first chamber")
    check_equal(part_stage(tomb, 1), 0, "the stage of the second chamber")
    check_equal(test_royal_tomb_part_can_take(tomb, 1), 0, "the second chamber is closed")

    test_royal_tomb_set_lamp_stock(tomb, FULL_LAMPS)
    check(send_worker(tomb, FigureType.stonemason), "work for a stonemason")
    check_equal(site_for(FigureType.stonemason), -1, "the part for a stonemason behind the first chamber")
    for (kind in fixed_array(BuildingType.small_royal_tomb, BuildingType.medium_royal_tomb, BuildingType.large_royal_tomb,
            BuildingType.grand_royal_tomb)) {
        check_equal(building_static_guild_worker_terrain(kind), int(TerrainUsage.any), "the way of the guild workers to {kind}")
    }

    let guild = test_building_place(BuildingType.artisans_guild, map_center())
    check_building_placed(guild, BuildingType.artisans_guild)
    send_artisan(tomb, guild, Resource.clay, Resource.paint, CLAY)
    check_equal(part_stage(tomb, 1), CUTTING, "the stage of the second chamber behind the clay")
    check_equal(test_royal_tomb_part_can_take(tomb, 1), 1, "the second chamber is open")
    send_artisan(tomb, guild, Resource.paint, Resource.clay, PAINT)
    check_equal(test_royal_tomb_part_can_take(tomb, 0), 0, "the painted chamber takes no worker")
    check_equal(test_royal_tomb_progress(tomb), 13, "the progress after one chamber")

    for (_ in range(length(CHAMBER_WORK) * DONE)) {
        if (!send_worker(tomb, FigureType.stonemason)) {
            send_worker(tomb, FigureType.tomb_artisan)
        }
    }
    check_equal(test_royal_tomb_progress(tomb), 100, "the progress after all chambers")
    for (chamber in range(length(CHAMBER_WORK))) {
        check_equal(part_stage(tomb, chamber), DONE, "the stage of the chamber {chamber}")
    }
    check_equal(part_stage(tomb, length(CHAMBER_WORK)), 0, "the stage of the closed rock")
    test_building_update_day(tomb)
    check_equal(test_monument_phase(tomb), FINISHED, "the stage of the finished tomb")

    let lamps = test_royal_tomb_lamp_stock(tomb)
    check_equal(string(test_save_roundtrip("064_royal_tomb")), "", "the differences after the save and the load")
    check_equal(length(monument_parts(tomb)), 167, "the parts after the load")
    check_equal(test_royal_tomb_progress(tomb), 100, "the progress after the load")
    check_equal(test_royal_tomb_lamp_stock(tomb), lamps, "the lamps after the load")
    check_no_log("[record-overflow]")
}
