module view_panels

require engine_natives
require game/look/clouds

let UI_PHASES = fixed_array("window", "ui_record", "ui_render")

function build_planner_panel() {
    if (!imgui_tree_node("Build planer")) {
        return
    }
    var planner & = unsafe(city_planner())
    let first = int2(planner.start.x, planner.start.y)
    let last = int2(planner.end.x, planner.end.y)
    imgui_begin_table("Build planer")
    edit_row("type", planner.build_type)
    edit_row("in progress", planner.in_progress)
    edit_row("draw as con.", planner.draw_as_constructing)
    edit_row("orientation abs", planner.absolute_orientation)
    edit_row("orientation rel", planner.relative_orientation)
    edit_row("variant:", planner.building_variant)
    show_row("start", first)
    edit_row("end", planner.end_x)
    show_row("screen start", camera_tile_to_screen(first))
    show_row("screen ebd", camera_tile_to_screen(last))
    edit_row("cost:", planner.total_cost)
    imgui_end_table()
    imgui_tree_pop()
}

function camera_panel() {
    if (!imgui_tree_node("Camera")) {
        return
    }
    let mouse = mouse_pos()
    let screen = pixel_to_screentile(mouse)
    imgui_begin_table("Camera")
    show_row("view min", camera_scroll_min())
    show_row("view max", camera_scroll_max())
    show_row("pixel min", int2(0))
    show_row("zoom", zoom_percentage())
    show_row("scale", zoom_scale())
    show_row("target", zoom_target())
    show_row("delta", zoom_delta())
    show_row("mouse", mouse)
    show_row("tile", screen)
    show_row("point", screen_to_tile(screen))
    edit_row("grid_offset", camera_mouse_grid_offset())
    show_row("terrain type", camera_mouse_terrain())
    imgui_end_table()
    imgui_tree_pop()
}

function clouds_panel() {
    if (!imgui_tree_node("Clouds")) {
        return
    }
    if (imgui_button("Reset Clouds")) {
        clouds_reset()
    }
    var sky & = unsafe(*cloud_sky())
    var config & = unsafe(sky.config)
    imgui_begin_table("Clouds")
    edit_row("num_cloud_ellipses", config.num_cloud_ellipses)
    edit_row("cloud_alpha_increase", config.cloud_alpha_increase)
    edit_row("cloud_columns", config.cloud_columns)
    edit_row("cloud_rows", config.cloud_rows)
    edit_row("cloud_width", config.cloud_width)
    edit_row("cloud_height", config.cloud_height)
    edit_row("cloud_size_ratio", config.cloud_size_ratio)
    edit_row("cloud_scale", config.cloud_scale)
    edit_row("cloud_min_creation_timeout", config.cloud_min_creation_timeout)
    edit_row("cloud_max_creation_timeout", config.cloud_max_creation_timeout)
    edit_row("pause_min_frames", config.pause_min_frames)
    imgui_end_table()
    for (i in range(sky.count)) {
        imgui_tree_node("Cloud{i}", "Cloud {i}")
    }
    imgui_tree_pop()
}

function sound_panel() {
    if (!imgui_tree_node("Sound")) {
        return
    }
    imgui_begin_table("Sound")
    for (i in range(sound_channel_count())) {
        let channel & = unsafe(sound_channel_at(i))
        if (channel.playing) {
            show_row("Channel{i}", "L:{channel.left_pan} R:{channel.right_pan} {channel.file}")
        }
    }
    imgui_end_table()
    imgui_tree_pop()
}

function game_time_panel() {
    if (!imgui_tree_node("Game Time")) {
        return
    }
    var time & = unsafe(game_time())
    imgui_begin_table("Game Time")
    edit_row("day:", time.day)
    edit_row("month:", time.month)
    edit_row("year:", time.year)
    show_row("abs. tick:", game_simtime_absolute_tick(true))
    show_row("year tick:", game_simtime_absolute_tick(false))
    show_row("abs. day:", game_simtime_absolute_day(true))
    show_row("year day:", game_simtime_absolute_day(false))
    imgui_end_table()
    imgui_tree_pop()
}

function game_ui_panel() {
    if (!imgui_tree_node("Game UI")) {
        return
    }
    var windows & = unsafe(imgui_debug_windows())
    imgui_checkbox("Metrics/Debugger", windows.metrics)
    imgui_checkbox("ID stack tool", windows.id_stack)
    imgui_checkbox("Debug log", windows.debug_log)
    imgui_begin_table("Game UI")
    show_row("frame ms", frame_ms())
    for (phase in UI_PHASES) {
        show_row(phase, frame_phase_ms(phase))
    }
    imgui_end_table()
    imgui_tree_pop()
}
