require tests/land

let COMPLEX = BuildingType.temple_complex_osiris

function count_owned_tiles(complex : int; tile : int2) : int {
    var owned = 0
    for (part in tile_box(tile - int2(16), tile + int2(16))) {
        let id = building_at(part.x, part.y)
        owned += id != 0 && building_main_id(id) == complex ? 1 : 0
    }
    return owned
}

[export]
function run_test() {
    for (view in range(4)) {
        start_city(50000)
        camera_rotate_north()
        for (_ in range(view)) {
            camera_rotate_right()
        }
        let tile = test_find_buildable_tile(COMPLEX)
        check(tile.x >= 0, "a site for a temple complex in the view {view}")
        let complex = test_building_place(COMPLEX, tile)
        check_building_placed(complex, COMPLEX)
        check_equal(count_owned_tiles(complex, tile), 91, "tiles of the temple complex in the view {view}")
    }
    camera_rotate_north()
}
