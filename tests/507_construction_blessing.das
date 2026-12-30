require tests/monuments

let SPEEDUP = "gameopt_pyramid_speedup"
let MASTABA = BuildingType.small_mastaba
let MAJOR = "god_major_blessing {int(God.god_ptah)}"
let MINOR = "god_minor_blessing ptah"
let WORK_TICKS = 40
let TILE_DONE = 200

function place_mastaba() : int {
    start_monument_city()
    return place_monument(MASTABA, map_center() - int2(5, 2), 10)
}

function blocks_after(mastaba : int; blessing : string) : int {
    let blocks = pyramid_remaining_blocks(mastaba)
    test_run_console_command(blessing)
    test_run_ticks(WORK_TICKS)
    return blocks - pyramid_remaining_blocks(mastaba)
}

function check_blessing(mastaba : int; blessing : string; blocks : int; what : string) {
    check_equal(blocks_after(mastaba, blessing), blocks, "the blocks of {blessing} {what}")
}

function check_saved_blessing(mastaba : int) {
    let blocks = pyramid_remaining_blocks(mastaba)
    test_run_console_command(MAJOR)
    test_run_ticks(5)
    save_and_load("test_construction_blessing.svx")
    test_run_ticks(WORK_TICKS)
    check_equal(blocks - pyramid_remaining_blocks(mastaba), 10, "the blocks of a blessing after loading")
}

function prepared_tiles(mastaba : int) : int {
    var tiles = 0
    var done = 0
    for (part in monument_parts(mastaba)) {
        let size = building_at(part).size
        for (i in range(size * size)) {
            tiles++
            done += (building_at(part).tile + int2(i % size, i / size)).monument_progress() >= TILE_DONE ? 1 : 0
        }
    }
    return test_monument_phase(mastaba) * tiles + done
}

[export]
function run_test() {
    set_feature(SPEEDUP, false)
    let mastaba = place_mastaba()
    for (_ in range(2)) {
        test_monument_set_all_progress(mastaba, TILE_DONE)
        test_building_update_day(mastaba)
    }
    pyramid_start_block_phase(mastaba)
    check_blessing(mastaba, MAJOR, 0, "without the option")
    set_feature(SPEEDUP, true)
    check_blessing(mastaba, MINOR, 10, "below 50%")
    let messages = city_message_count()
    check_blessing(mastaba, MAJOR, 20, "below 50%")
    check(city_message_count() > messages, "the message of the blessing")
    check_blessing(mastaba, MINOR, 0, "from 50 to 75%")
    check_saved_blessing(mastaba)
    check_blessing(mastaba, MAJOR, 10, "from 50 to 75%")
    check_blessing(mastaba, MAJOR, 0, "above 75%")

    let site = place_mastaba()
    let prepared = prepared_tiles(site)
    test_run_console_command(MAJOR)
    test_run_ticks(60)
    check_equal(prepared_tiles(site) - prepared, 40, "the tiles of the site a major blessing prepares")
}
