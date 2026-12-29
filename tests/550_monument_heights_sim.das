require tests/monuments
require daslib/strings_boost

// The heights of a pyramid or mastaba under construction come from the simulation, not from the draw: they are there as
// soon as blocks are laid, do not follow the camera, survive a save, and the draw never writes them.

let SAVE = "t580"
let PART_SIZE = 2

function tile_heights(monument : int) : array<int> {
    var heights : array<int>
    for (part in monument_parts(monument)) {
        let tile = building_tile(part)
        for (y in range(tile.y, tile.y + PART_SIZE)) {
            for (x in range(tile.x, tile.x + PART_SIZE)) {
                heights.push(test_map_building_height(x, y))
            }
        }
    }
    return <- heights
}

struct Site {
    monument : int
    heights : string

    function place(kind : BuildingType; tile : int2; blocks : int) {
        self.monument = place_in_block_phase(kind, tile)
        check(building_at(self.monument).boost_engine_blocks(blocks) > 0, "{kind} takes blocks")
        self.heights = join(tile_heights(self.monument), ",")
    }

    function check_height() {
        var highest = 0
        for (height in tile_heights(self.monument)) {
            highest = max(highest, height)
        }
        check(highest > 0, "the height of the monument {self.monument} before any draw")
    }

    function check_same(what : string) {
        check_equal(join(tile_heights(self.monument), ","), self.heights, "the heights of {self.monument} after {what}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(900000)
    camera_rotate_north()
    var pyramid = Site()
    var mastaba = Site()
    pyramid.place(BuildingType.small_pyramid, map_center() - int2(14, 5), 30)
    mastaba.place(BuildingType.small_mastaba, map_center() + int2(4, -2), 20)
    if (building_params(BuildingType.small_pyramid).first_image("corner_bricks") > 0) {
        pyramid.check_height()
        mastaba.check_height()
    }

    test_draw_frames(3)
    camera_rotate_left()
    test_draw_frames(3)
    pyramid.check_same("a turn of the camera")
    mastaba.check_same("a turn of the camera")
    camera_rotate_north()

    check(test_save_memory(SAVE) && test_load_memory(SAVE), "the save and the load")
    pyramid.check_same("the load")
    mastaba.check_same("the load")
    check_no_log("[draw-phase] map_building_height_set")
}
