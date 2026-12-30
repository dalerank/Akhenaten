require tests/land

let STALE_IMAGE = 123456

[export]
function run_test() {
    start_city()
    let canal = map_center()
    let shore = canal + int2(1, 0)
    for (tile in fixed_array(canal, shore)) {
        map_terrain_remove(tile, TERRAIN_ALL)
        map_image_set(tile, 0)
    }
    map_tiles_set_canal(canal)
    check(map_terrain_is(canal, TERRAIN_CANAL), "the canal is placed")
    map_image_set(canal, STALE_IMAGE)
    check_equal(map_image_at(canal), STALE_IMAGE, "the image of the canal before the water")

    map_tiles_set_water(shore)
    check(map_terrain_is(shore, TERRAIN_WATER), "the water is placed")
    check_not_equal(map_image_at(canal), STALE_IMAGE, "the image of the canal beside the water")
    check_not_equal(map_image_at(canal), 0, "the image of the canal beside the water")
}
