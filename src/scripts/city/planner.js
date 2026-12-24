log_info("akhenaten: city_planner.js started")

city_planner = extend(__city_planner, {
    // => build_type
    // => in_progress
    // => construction_update_items
    // => should_update_land_routing
    // => preview_allow_result

    preview_path: null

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
    draw_overlay_tile: __city_planner_draw_overlay_tile
    draw_tile_graphics_array: __city_planner_draw_tile_graphics_array
    init_tiles: __city_planner_init_tiles
    update_tiles_building: __city_planner_update_tiles_building
    tile_to_pixel: __lookup_tile_to_pixel
    tile_grid_offset: __city_planner_tile_grid_offset
    set_warning: __city_planner_set_warning

    rotate_by_hotkey: function() {
        var allow_rotate = city.get_building_params_by_type(city_planner.build_type).flag("allow_rotate")

        if (!game_features.gameui_rotate_manually && !allow_rotate) {
            return
        }

        var rotation = city_planner.global_rotation + 1
        if (rotation > 3) {
            rotation = 0
        }

        city_planner.global_rotation = rotation
        // Keep relative_orientation in sync — mastaba (and others) place via absolute_orientation
        // derived from relative, not global_rotation alone.
        city_planner.relative_orientation = rotation
        city_planner.road_orientation = city_planner.road_orientation == 1 ? 2 : 1
    }
})

[es=event_rotate_building]
function city_planner_on_rotate_building(ev) {
    if (__city_planner_auto_cycle_next_type()) {
        return
    }
    if (city.get_building_params_by_type(city_planner.build_type).flag("is_statue")
        && !game_features.gameplay_change_statue_variants) {
        __city_planner_next_building_variant()
        return
    }
    city_planner.rotate_by_hotkey()
    __city_planner_update_orientations()
}

[es=event_change_building_variant]
function city_planner_on_change_building_variant(ev) {
    __city_planner_next_building_variant()
}
