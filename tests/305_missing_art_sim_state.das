require tests/integral_test

let STATE = 778355258
let HOUSE_KEYS = fixed_array("_1", "_1", "_2", "_2")
let ALL_TERRAIN = (TERRAIN_WATER | TERRAIN_CANAL | TERRAIN_ROAD | TERRAIN_ROCK | TERRAIN_TREE | TERRAIN_BUILDING
    | TERRAIN_SHRUB | TERRAIN_FLOODPLAIN | TERRAIN_RUBBLE | TERRAIN_GARDEN | TERRAIN_MEADOW | TERRAIN_MARSHLAND
    | TERRAIN_DUNE | TERRAIN_ORE | TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP)
let RADIUS = 12

function clear_area(first, last : int2) {
    for (y in range(first.y, last.y + 1)) {
        for (x in range(first.x, last.x + 1)) {
            map_terrain_remove(int2(x, y), ALL_TERRAIN)
            map_image_set(int2(x, y), 0)
        }
    }
}

function paint(first, size : int2; terrain : int) {
    for (y in range(first.y, first.y + size.y)) {
        for (x in range(first.x, first.x + size.x)) {
            map_terrain_add(int2(x, y), terrain)
        }
    }
}

function paint_plaza(first, size : int2) {
    paint(first, size, TERRAIN_ROAD)
    for (y in range(first.y, first.y + size.y)) {
        for (x in range(first.x, first.x + size.x)) {
            test_plaza_mark_tile(x, y)
        }
    }
    test_plaza_update_all()
}

[export]
function run_test() {
    test_reload_city_session()
    let first = map_center() - int2(RADIUS)
    let last = map_center() + int2(RADIUS)
    clear_area(first, last)

    paint(first, int2(5, 4), TERRAIN_ROCK)
    paint(first + int2(5, 1), int2(1, 2), TERRAIN_ROCK)
    paint(first + int2(7, 0), int2(4, 3), TERRAIN_ORE | TERRAIN_ROCK)
    paint(first + int2(12, 0), int2(6, 5), TERRAIN_DUNE)
    paint(first + int2(0, 6), int2(5, 5), TERRAIN_GARDEN)
    paint(first + int2(5, 6), int2(2, 1), TERRAIN_GARDEN)
    test_tiles_update_all_rocks()
    test_tiles_update_all_dunes()
    test_gardens_update_all()
    paint_plaza(first + int2(0, 13), int2(5, 4))
    check_equal(test_map_sim_state_hash(first.x, first.y, last.x, last.y), STATE, "the state of the land")

    for (key, i in HOUSE_KEYS, count()) {
        let house = create_house(BuildingType.house_sturdy_hut, first + int2(14 + 2 * i, 14), 0)
        check_equal(test_house_image_key(house), key, "the image key of the house {i}")
    }
}
