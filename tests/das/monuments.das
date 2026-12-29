module monuments shared public

require strings
require tests/integral_test public

let BLOCK_PHASE = 2
let FINISHED = -1
let HALF_BUILT = 50
let RICH_CITY = 500000
let SCREENSHOT_FRAMES = 2
let COURSES_PER_RING = 6

function monument_parts(id : int) : array<int> {
    var parts : array<int>
    var part = building_at(id).main_part()
    for (_ in range(400)) {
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
