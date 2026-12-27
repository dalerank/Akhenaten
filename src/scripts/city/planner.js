log_info("akhenaten: city_planner.js started")

city_planner = extend(__city_planner, {
    update: __city_planner_update
    can_be_placed: __city_planner_can_be_placed
    construction_start: __city_planner_construction_start
    construction_update: __city_planner_construction_update
    construction_finalize: __city_planner_construction_finalize
    construction_cancel: __city_planner_construction_cancel
    last_created_building_id: __city_planner_last_created_building_id
    validate_last_created: __city_planner_validate_last_created

    draw_from_below: __city_planner_draw_from_below
    draw_flat_tile: __city_planner_draw_flat_tile
    tile_to_pixel: __lookup_tile_to_pixel
    tile_grid_offset: __city_planner_tile_grid_offset
})
