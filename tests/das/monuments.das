module monuments shared public

require daslib/strings_boost
require tests/integral_test public

let BLOCK_PHASE = 2
let FINISHED = -1
let HALF_BUILT = 50
let RICH_CITY = 500000
let SCREENSHOT_FRAMES = 2
let COURSES_PER_RING = 6
let LONGEST_WORK = 2000
let MOST_PARTS = 600

function monument_parts(id : int) : array<int> {
    var parts : array<int>
    var part = building_at(id).main_part()
    for (_ in range(MOST_PARTS)) {
        if (part != null) {
            parts.push(int(part.id))
            part = part.next_part()
        }
    }
    return <- parts
}

function start_monument_city() {
    test_reload_city_session()
    test_set_treasury(RICH_CITY)
}

function place_monument(kind : BuildingType; tile : int2; parts : int) : int {
    let id = test_building_place(kind, tile)
    if (!check_building_placed(id, kind)) {
        panic("no monument to test")
    }
    check_equal(length(monument_parts(id)), parts, "the parts of {kind}")
    return id
}

function place_free_monument(kind : BuildingType; tile : int2; parts : int) : int {
    let treasury = city_finance_treasury()
    let id = place_monument(kind, tile, parts)
    check_equal(city_finance_treasury(), treasury, "the treasury after {kind}")
    return id
}

function check_no_second(kind : BuildingType; tile : int2) {
    check_equal(test_building_place(kind, tile), 0, "a second {kind}")
}

function check_second_site(kind : BuildingType; tile : int2) {
    check_equal(test_placement(kind, tile), CAN_PLACE, "the second site of {kind}")
}

function stock_yard(resource : Resource; amount : int; tile : int2) : int {
    let yard = test_building_place(BuildingType.storage_yard, tile)
    check_building_placed(yard, BuildingType.storage_yard)
    test_building_set_workers(yard, int(building_at(yard).max_workers))
    check(test_storage_yard_add_resource(yard, resource, amount), "the yard takes {amount} of {resource}")
    return yard
}

function place_in_block_phase(kind : BuildingType; tile : int2) : int {
    let monument = test_building_place(kind, tile)
    if (check(monument != 0, "{kind} is placed")) {
        test_monument_set_phase(monument, BLOCK_PHASE)
        pyramid_start_block_phase(monument)
        check_equal(test_monument_phase(monument), BLOCK_PHASE, "the phase of {kind}")
    }
    return monument
}

function set_stage(id, stage : int) {
    test_monument_set_phase(id, stage)
    test_pump_frames(2)
}

function check_stage(id, stage : int) {
    set_stage(id, stage)
    check_equal(building_at(id).monument_stage, stage, "the stage of the monument {id}")
}

function check_stages(id, stages : int; walk) {
    check_equal(building_at(id).monument_stages, stages, "the stages of the monument {id}")
    for (stage in walk) {
        check_stage(id, stage)
    }
}

function check_finishes(id : int) {
    set_stage(id, building_at(id).monument_stages)
    check_equal(building_at(id).monument_stage, FINISHED, "the stage of the finished monument {id}")
}

function check_polishing(id, stage : int) {
    test_monument_set_phase(id, stage)
    test_monument_set_all_progress(id, HALF_BUILT)
    test_pump_frames(2)
    check_equal(building_at(id).monument_stage, stage, "the stage of the polished monument {id}")
    check_equal(building_at(id).monument_material_pct, 100, "polishing needs no material")
    check(building_at(id).monument_needs_stonemason, "polishing needs stonemasons")
}

function check_trades(id : int; carpenter, stonemason : bool) {
    let stage = building_at(id).monument_stage
    check_equal(monument_has_free_spot(*building_at(id), FigureType.carpenter), carpenter, "a carpenter at the stage {stage}")
    check_equal(monument_has_free_spot(*building_at(id), FigureType.stonemason), stonemason, "a stonemason at the stage {stage}")
}

function work_ticks(work : block<() : int>) : int {
    for (tick in range(LONGEST_WORK)) {
        if (invoke(work) != 0) {
            return tick + 1
        }
    }
    return -1
}

function part_images(id : int) : array<int> {
    return <- [for (part in monument_parts(id)); test_building_current_image(part)]
}

struct BlockState {
    stage : int
    layer : int
    target_layers : int
    ramps : int2
}

function block_states(id : int) : array<BlockState> {
    var states : array<BlockState>
    for (part in monument_parts(id)) {
        let numbers <- [for (text in split(string(test_monument_part_state(part)), ",")); to_int(text)]
        states.push(BlockState(stage = numbers[1], layer = numbers[3], target_layers = numbers[4],
            ramps = int2(numbers[6], numbers[7])))
    }
    return <- states
}

function check_survives_save(id : int) {
    let kind = building_type(id)
    let stage = building_at(id).monument_stage
    let parts = length(monument_parts(id))
    let save = "monument_{kind}"
    check(test_save_memory(save) && test_load_memory(save), "the save and the load")
    test_drop_memory_save(save)
    check_equal(building_type(id), kind, "the type of the monument {id} after the load")
    check_equal(building_at(id).monument_stage, stage, "the stage of the monument {id} after the load")
    check_equal(length(monument_parts(id)), parts, "the parts of the monument {id} after the load")
}

function monument_rating_for(goals : array<BuildingType>) : int {
    test_monument_slots(goals)
    city_ratings_set_monument(monument_rating())
    return city().monument_rating
}

function has_art(id : int) : bool {
    return test_building_current_image(id) > 0
}

function check_screenshot(kind : int; name : string) {
    game_save_screenshot_as(kind, name)
    test_pump_frames(SCREENSHOT_FRAMES)
    check_log("{name}.png")
    check_no_log("Unable to write screenshot to")
}

function check_city_screenshot(id : int; name : string) {
    test_camera_center_building(id)
    test_process_events()
    window_go_back()
    test_pump_frames(3)
    check_screenshot(SCREENSHOT_FULL_CITY, name)
}

function check_stages_drawn(id : int; name : string; walk) {
    for (stage in walk) {
        test_monument_set_phase(id, stage)
        test_pump_frames(4)
        if (stage < building_at(id).monument_stages - 1) {
            check(has_art(id), "the image of the stage {stage}")
        }
        check_city_screenshot(id, "{name}_{stage}")
    }
}

function check_info_window(id : int) {
    with_info_window(id) {
        check_equal(int(object_info_bid()), id, "the building of the info window")
    }
}

function count_messages(name : string) : int {
    var messages = 0
    for (i in range(city_message_count())) {
        if (find("{lang_get_message_id(city_message_mm_text_id(i))}", name) >= 0) {
            messages++
        }
    }
    return messages
}

function build_by_blocks(kind : BuildingType; tile : int2; blocks, courses : int) : int {
    let id = place_in_block_phase(kind, tile)
    check_equal(pyramid_remaining_blocks(id), blocks, "the blocks of {kind}")
    building_at(id).pyramid_force_show_ramps(true)
    test_camera_center_building(id)

    var placed = 0
    for (course in range(courses)) {
        let last = course == courses - 1
        placed += building_at(id).boost_engine_blocks(last ? blocks - placed : blocks / courses)
        test_pump_frames(1)
    }
    check_equal(placed, blocks, "the blocks that {kind} took")
    check_equal(pyramid_remaining_blocks(id), 0, "the blocks {kind} still wants")
    if (has_art(id)) {
        test_pump_frames(4)
        check_screenshot(SCREENSHOT_FULL_CITY, "blocks_{int(kind)}")
    }

    test_building_update_day(id)
    if (test_monument_phase(id) != FINISHED) {
        test_building_update_day(id)
    }
    check_equal(test_monument_phase(id), FINISHED, "the stage of the finished {kind}")
    return id
}

function check_pyramid_completes(kind : BuildingType; tile : int2; blocks, rings : int) {
    build_by_blocks(kind, tile, blocks, rings * COURSES_PER_RING)
    check_equal(count_messages("pyramid_congratulations"), 1, "congratulations on {kind}")
}

enum Side {
    north
    east
    south
    west
}

let SIDES = fixed_array(Side.north, Side.east, Side.south, Side.west)
let COMPLEX_SIZE = 20
let COMPLEX_HALF = 9
let AHEAD = fixed_array(int2(0, -1), int2(1, 0), int2(0, 1), int2(-1, 0))
let ACROSS = fixed_array(int2(1, 0), int2(0, 1), int2(-1, 0), int2(0, -1))
let GATE = fixed_array(int2(COMPLEX_HALF, -1), int2(COMPLEX_SIZE, COMPLEX_HALF), int2(COMPLEX_HALF, COMPLEX_SIZE),
    int2(-1, COMPLEX_HALF))
let CAUSEWAY_LANES = 2
let LONGEST_CAUSEWAY = 80

struct Causeway {
    complex : int2
    side : Side = Side.east
    length : int = 4
    water : int = 3

    function const strip(step, lane : int) : int2 {
        let i = int(self.side)
        return self.complex + GATE[i] + AHEAD[i] * step + ACROSS[i] * lane
    }

    function const prepare() {
        for (lane in range(-1, CAUSEWAY_LANES + 1)) {
            for (step in range(self.length, self.length + self.water)) {
                map_terrain_add(self.strip(step, lane), TERRAIN_WATER)
            }
        }
        map_water_rebuild_shores()
        for (step in range(self.length)) {
            for (lane in range(CAUSEWAY_LANES)) {
                map_terrain_remove(self.strip(step, lane), TERRAIN_FLOODPLAIN)
            }
        }
    }

    function const owned(step, lane, complex_id : int) : bool {
        let tile = self.strip(step, lane)
        let id = building_at(tile.x, tile.y)
        if (building_at(id) == null) {
            return false
        }
        let kind = building_at(id).building_type
        return (id == complex_id || kind == BuildingType.mortuary_temple || kind == BuildingType.causeway
            || kind == BuildingType.valley_temple)
    }

    function const built(complex_id : int) : int {
        for (step in range(LONGEST_CAUSEWAY)) {
            for (lane in range(CAUSEWAY_LANES)) {
                if (!self.owned(step, lane, complex_id)) {
                    return step
                }
            }
        }
        return LONGEST_CAUSEWAY
    }

    function const check_built(complex_id : int) {
        check_equal(self.built(complex_id), self.length, "the causeway of the complex {complex_id}")
        for (step in range(self.length)) {
            for (lane in range(CAUSEWAY_LANES)) {
                let tile = self.strip(step, lane)
                check(map_terrain_is(tile, TERRAIN_BUILDING), "the causeway takes the tile {tile}")
            }
        }
    }
}

let ABU_SIMBEL_PARTS = 16
let ABU_SIMBEL_ROCK = TERRAIN_ROCK | TERRAIN_ROCK_NEAR_MONUMENT

function prepare_abu_simbel_site(tile : int2) {
    for (y in range(-13, 12)) {
        for (x in range(-7, 9)) {
            let at = tile + int2(x, y)
            map_terrain_remove(at, TERRAIN_NOT_CLEAR | TERRAIN_FLOODPLAIN | TERRAIN_ROCK_NEAR_MONUMENT)
            if (x >= -5 && x <= 3 && y >= -11 && y <= 9) {
                map_terrain_add(at, ABU_SIMBEL_ROCK)
            }
        }
    }
}

function place_abu_simbel() : int {
    start_monument_city()
    prepare_abu_simbel_site(map_center())
    return place_monument(BuildingType.abu_simbel, map_center(), ABU_SIMBEL_PARTS)
}

function place_only_library() : int {
    let second = int2(60, 40)
    check_second_site(BuildingType.alexandria_library, second)
    let library = place_monument(BuildingType.alexandria_library, int2(40), 25)
    check_no_second(BuildingType.alexandria_library, second)
    return library
}

function finish_library(library : int) {
    test_alexandria_library_finish(library)
    test_pump_frames(2)
    check_equal(test_monument_phase(library), FINISHED, "the stage of the finished library")
    check_equal(monument_rating_for([BuildingType.alexandria_library]), 22, "the rating of the library")
}

struct Obelisk {
    kind : BuildingType
    size : int
    granite : int
    stages : int
    name : string
}

function check_obelisk(obelisk : Obelisk) {
    start_monument_city()
    let tile = map_center() + int2(4, -2)
    let second = tile + int2(10)
    check_equal(test_building_place(obelisk.kind, tile), 0, "an obelisk without granite")
    stock_yard(Resource.granite, obelisk.granite, map_center() - int2(20))
    check_equal(test_yards_stored_staffed(Resource.granite), obelisk.granite, "the granite in the yard")
    check_second_site(obelisk.kind, second)

    let id = place_monument(obelisk.kind, tile, 1)
    check_equal(building_static_building_size(obelisk.kind), obelisk.size, "the size of the obelisk")
    check_equal(test_yards_stored_staffed(Resource.granite), 0, "the granite after the obelisk")
    stock_yard(Resource.granite, obelisk.granite, map_center() - int2(20, 0))
    check_no_second(obelisk.kind, second)
    check_no_second(BuildingType.small_obelisk, second)

    stock_yard(Resource.timber, 200, map_center() - int2(0, 20))
    let carpenter = create_figure(FigureType.carpenter, tile)
    building_at(id).add_workers(*figure_at(carpenter))
    check_equal(building_at(id).monument_workers, 1, "the workers of the obelisk")
    test_monument_set_phase(id, 0)
    check(test_monument_work(id, carpenter), "the work of the carpenter on the obelisk")
    check_equal(test_monument_phase(id), 1, "the stage after the scaffold")
    check_info_window(id)

    check_equal(building_at(id).monument_stages, obelisk.stages, "the stages of the obelisk")
    check_finishes(id)
    if (has_art(id)) {
        check_city_screenshot(id, "{obelisk.name}_city")
        check_screenshot(SCREENSHOT_DISPLAY, "{obelisk.name}_window")
    }
}
