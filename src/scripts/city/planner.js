log_info("akhenaten: city_planner.js started")

city_planner = extend(__city_planner, {
    // => build_type
    // => in_progress
    // => construction_update_items
    // => should_update_land_routing
    // => preview_allow_result

    update: __city_planner_update
    can_be_placed: __city_planner_can_be_placed
    construction_start: __city_planner_construction_start
    construction_update: __city_planner_construction_update
    construction_finalize: __city_planner_construction_finalize
    construction_cancel: __city_planner_construction_cancel
    last_created_building_id: __city_planner_last_created_building_id
    validate_last_created: __city_planner_validate_last_created

    draw_blocked: __city_planner_draw_blocked
    draw_ghost: __city_planner_draw_ghost
    draw_ghost_overlay: __city_planner_draw_ghost_overlay
    draw_from_below: __city_planner_draw_from_below
    draw_flat_tiles: __city_planner_draw_flat_tiles
    draw_flat_tile: __city_planner_draw_flat_tile
    draw_isometric_ghost: __city_planner_draw_isometric_ghost
    draw_tile_graphics_array: __city_planner_draw_tile_graphics_array
    init_tiles: __city_planner_init_tiles
    update_tiles_building: __city_planner_update_tiles_building
    tile_to_pixel: __lookup_tile_to_pixel
    tile_grid_offset: __city_planner_tile_grid_offset
    set_warning: __city_planner_set_warning
})
