require tests/integral_test

[export]
function run_test() {
    test_reload_city_session()
    ui_window_city_show()
    let tile = map_center()
    let lot = create_building(BuildingType.house_crude_hut, tile)
    if (image_size(map_image_at(tile)).y > 0) {
        test_camera_center_building(lot)
        test_draw_frames(2)
        check(test_map_render_tall(tile.x, tile.y), "the top of the sign is drawn")
    }
}
