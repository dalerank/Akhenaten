require tests/land

[export]
function run_test() {
    start_city()
    let corner = map_center()
    for (tile in tile_box(corner, corner + int2(1))) {
        lay_road(tile)
        test_set_desirability(tile.x, tile.y, 20)
        tile_at(tile).mark_plaza()
    }
    update_plaza_images()
    check_equal(test_map_multi_tile_size(corner.x, corner.y), 2, "the size of a plaza of four tiles")
    map_terrain_add(corner + int2(1), TERRAIN_CANAL)
    update_plaza_images()
    check_equal(test_map_multi_tile_size(corner.x, corner.y), 1, "the size of a plaza beside a canal")
}
