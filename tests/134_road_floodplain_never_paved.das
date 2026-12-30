require tests/land

function check_paved(tile : int2; want : bool; what : string) {
    lay_road(tile)
    test_set_desirability(tile.x, tile.y, 20)
    check_equal(tile_at(tile).is_paved_road(), want, what)
}

[export]
function run_test() {
    start_city()
    let center = map_center()
    test_prepare_terrain_patch(center, 4, TERRAIN_FLOODPLAIN)
    check_paved(center, false, "a paved road on the floodplain")
    check_paved(center + int2(8), true, "a paved road on dry land")
}
