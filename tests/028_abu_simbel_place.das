require tests/monuments

let ABU_SIMBEL = BuildingType.abu_simbel
let SMALL_PARTS = fixed_array(int2(1, 7), int2(1, -11), int2(-5, 4), int2(-5, 1), int2(-5, -2), int2(-5, -5), int2(-5, -8),
    int2(-2, 7), int2(-2, -11), int2(-5, 7), int2(-5, -11), int2(-2, -2), int2(1, -2), int2(4, -2))
let BIG_PARTS = fixed_array(int2(-2, 1), int2(-2, -8))
let ENTRANCE = int2(5, -1)
let CORNER = int2(-5, -11)
let COMPLETE = 56

function fits(tile : int2) : bool {
    return test_abu_simbel_site_fits(tile.x, tile.y) != 0
}

function check_part(part : int; tile : int2; size : int) {
    check_equal(building_tile(part), tile, "the tile of the part {part}")
    var tiles = 0
    while (building_at(tile.x + tiles, tile.y) == part) {
        tiles++
    }
    check_equal(tiles, size, "the size of the part {part}")
}

[export]
function run_test() {
    start_monument_city()
    let tile = map_center()
    check_equal(test_building_place(ABU_SIMBEL, tile), 0, "Abu Simbel without cliffs")
    prepare_abu_simbel_site(tile)
    for (y in range(-11, 10)) {
        map_terrain_remove(tile + int2(-5, y), TERRAIN_ROCK_NEAR_MONUMENT)
    }
    check(!fits(tile), "plain rock is no site")
    prepare_abu_simbel_site(tile)
    map_terrain_add(tile + ENTRANCE, ABU_SIMBEL_ROCK)
    check(!fits(tile), "rock under the entrance is no site")
    prepare_abu_simbel_site(tile)
    check(fits(tile), "the prepared site")
    check(!fits(tile + int2(1, 0)), "one tile off the prepared site")

    let monument = place_free_monument(ABU_SIMBEL, tile, ABU_SIMBEL_PARTS)
    let parts <- monument_parts(monument)
    for (offset, i in SMALL_PARTS, count()) {
        check_part(parts[i], tile + offset, 3)
    }
    for (offset, i in BIG_PARTS, count(length(SMALL_PARTS))) {
        check_part(parts[i], tile + offset, 6)
    }
    check(!map_terrain_is(tile + CORNER, TERRAIN_ROCK), "the rock gives way to the building")
    check(map_terrain_is(tile + CORNER, TERRAIN_BUILDING), "the building on the rock")
    check_equal(test_monument_access_point(monument), tile + int2(7, -1), "the staging tile")
    check_equal(test_abu_simbel_stage(monument), 0, "the first stage")
    check_equal(test_abu_simbel_progress(monument), 0, "the first progress")

    let second = tile + int2(25, 0)
    prepare_abu_simbel_site(second)
    check(fits(second), "the second site")
    check_no_second(ABU_SIMBEL, second)

    test_abu_simbel_set_stage(monument, COMPLETE)
    check_equal(test_monument_phase(monument), FINISHED, "the stage of the finished Abu Simbel")
    check_equal(test_abu_simbel_progress(monument), 100, "the last progress")
    check_equal(monument_rating_for([ABU_SIMBEL]), 44, "the rating of Abu Simbel")
}
