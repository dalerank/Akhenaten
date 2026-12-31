module figure_lines

require engine_natives

let ROUTE_IMAGES = 1
let ROUTE_NODE = 3
let ROUTE_CORNER = 10
let ROUTE_ALONG_Y = 0
let ROUTE_ALONG_X = 1
let STEPS = fixed_array(int2(0, -1), int2(1, -1), int2(1, 0), int2(1, 1), int2(0, 1), int2(-1, 1), int2(-1, 0), int2(-1, -1))

[debug_overlay]
function figure_lines(var f : Figure) {
    let figure & = unsafe(figure_fields(int(f.id)))
    let shown = int(figure.draw_mode)
    if ((shown & FIGURE_DRAW_OVERLAY) != 0) {
        state_lines(f, figure)
    }
    if ((shown & FIGURE_DRAW_ROUTING) != 0) {
        if (int(figure.routing_path_id) != 0) {
            draw_route(figure)
        }
        route_lines(f, figure)
    }
    if ((shown & FIGURE_DRAW_CARRY) != 0 && int(figure.resource_id) != 0) {
        f.add_debug_line("Resource: {int(figure.resource_id)}")
        f.add_debug_line("Amount: {int(figure.resource_amount_full)}")
        f.add_debug_line("Collecting: {int(figure.collecting_item_id)}")
    }
    if ((shown & FIGURE_DRAW_BUILDING) != 0) {
        let home = int(figure.home_building_id)
        let target = int(figure.destination_building_id)
        f.add_debug_line("Home: {home} (slot: {home > 0 ? get_building(home).figure_slot(f) : -1})")
        f.add_debug_line("Dest: {target} (slot: {target > 0 ? get_building(target).figure_slot(f) : -1})")
    }
    if ((shown & FIGURE_DRAW_CROSS_COUNTRY) != 0) {
        cross_country_lines(f, figure)
    }
    if (f.is_enemy_archer) {
        draw_archer_targets(f, figure)
    } elif (f.is_fast_sword) {
        draw_swordsman_targets(f, figure)
    } elif ((shown & FIGURE_DRAW_BUILDING) != 0) {
        if (figure.kind == FigureType.homeless) {
            draw_home_slot(f, int(figure.home_building_id))
        } elif (figure.kind == FigureType.immigrant) {
            f.add_debug_line("Home: {int(figure.home_building_id)}")
        }
    }
}

function state_lines(var f : Figure; figure : FigureFields) {
    f.add_debug_line("ID: {int(figure.id)}")
    f.add_debug_line("Type: {int(figure.kind)}")
    f.add_debug_line("Action: {int(figure.action_state)}")
    f.add_debug_line("Wait: {int(figure.wait_ticks)}")
    f.add_debug_line("Roam: {int(figure.roam_length)}")
    if (figure.tile.grid_offset != -1) {
        draw_tile_box(pixel(figure.tile), COLOR_LIGHT_BLUE, COLOR_GREEN)
    }
    f.add_debug_line("Tile: ({figure.tile.x}, {figure.tile.y})")
    f.add_debug_line("Grid: {figure.tile.grid_offset}")
    f.add_debug_line("Progress: {int(figure.progress_on_tile)}")
    f.add_debug_line("Path Tile: {int(figure.routing_path_current_tile)}")
}

function draw_route(figure : FigureFields) {
    let node = pack_image(Pack.custom, ROUTE_IMAGES, ROUTE_NODE)
    draw_map_ghost(node, pixel(get_building(int(figure.destination_building_id)).tile), COLOR_MASK_GREEN)
    draw_map_ghost(node, pixel(figure.destination_tile), COLOR_MASK_GREEN)
    draw_route_image(ROUTE_NODE, figure.tile)
    let half_step = int(figure.progress_on_tile) < 8 ? 1 : 0
    var tile = int2(figure.tile.x, figure.tile.y)
    for (index in range(int(figure.routing_path_current_tile) - half_step, int(figure.routing_path_length))) {
        let direction = route_direction(int(figure.routing_path_id), index)
        if (direction >= 0 && direction < length(STEPS)) {
            tile += STEPS[direction]
        }
        let image = (direction == 0 || direction == 4 ? ROUTE_ALONG_Y
            : direction == 2 || direction == 6 ? ROUTE_ALONG_X : ROUTE_CORNER)
        draw_route_image(image, Tile(tile.x, tile.y))
    }
}

function draw_route_image(image : int; tile : Tile) {
    draw_map_image(pack_image(Pack.custom, ROUTE_IMAGES, image), int2(float2(pixel(tile)) * view_scale()), COLOR_MASK_NONE)
}

function route_lines(var f : Figure; figure : FigureFields) {
    if (int(figure.routing_path_id) != 0) {
        f.add_debug_line("Path ID: {int(figure.routing_path_id)}")
        f.add_debug_line("Path Tile: {int(figure.routing_path_current_tile)}")
        f.add_debug_line("Path Length: {int(figure.routing_path_length)}")
    } else {
        f.add_debug_line("Roam Length: {int(figure.roam_length)}")
        f.add_debug_line("Roam Free: {figure.roam_wander_freely ? 1 : 0}")
        f.add_debug_line("Max Roam: {int(figure.max_roam_length)}")
    }
    f.add_debug_line("Terrain Usage: {int(figure.terrain_usage)}")
    let direction = int(figure.direction)
    let meaning = (direction == DIR_FIGURE_CAN_NOT_REACH ? " (CANNOT_REACH)" : direction == DIR_FIGURE_REROUTE ? " (REROUTE)"
        : direction == DIR_FIGURE_NONE ? " (NONE)" : "")
    f.add_debug_line("Direction: {direction}{meaning}")
    f.add_debug_line("Roam Turn: {int(figure.roam_turn_direction)}")
    f.add_debug_line("Progress on tile {int(figure.progress_on_tile)}")
}

function cross_country_lines(var f : Figure; figure : FigureFields) {
    if (figure.use_cross_country) {
        if (figure.tile.grid_offset != -1) {
            draw_tile_box(pixel(figure.tile), COLOR_NULL, COLOR_GREEN)
        }
        if (figure.destination_tile.grid_offset != -1) {
            draw_tile_box(pixel(figure.destination_tile), COLOR_NULL, COLOR_FONT_YELLOW)
        }
    }
    f.add_debug_line("CC Move: {figure.use_cross_country ? 1 : 0}")
    f.add_debug_line("CC Dir: {int(figure.cc_direction)}")
    f.add_debug_line("CC Coords: ({figure.cc_coords.x}, {figure.cc_coords.y})")
    f.add_debug_line("CC Dest: ({figure.cc_destination.x}, {figure.cc_destination.y})")
    f.add_debug_line("CC Delta XY: {int(figure.cc_delta_xy)}")
    f.add_debug_line("CC Delta: ({figure.cc_delta.x}, {figure.cc_delta.y})")
}

function draw_archer_targets(f : Figure; figure : FigureFields) {
    if ((int(figure.draw_mode) & FIGURE_DRAW_ROUTING) == 0 || int(figure.formation_id) <= 0) {
        return
    }
    draw_target_building(int(get_formation(int(figure.formation_id)).destination_building_id))
    recolor_tile(figure.destination_tile, COLOR_LIGHT_BLUE)
    recolor_tile(f.last_target, COLOR_RED)
    draw_target_figure(int(figure.target_figure_id))
}

function draw_swordsman_targets(var f : Figure; figure : FigureFields) {
    if ((int(figure.draw_mode) & FIGURE_DRAW_ROUTING) == 0 || int(figure.formation_id) <= 0) {
        return
    }
    let m & = unsafe(get_formation(int(figure.formation_id)))
    let target = int(m.destination_building_id)
    f.add_debug_line("formation_id: {int(figure.formation_id)}")
    f.add_debug_line("index_in_formation: {int(figure.index_in_formation)}")
    f.add_debug_line("destination_building_id: {target}")
    draw_target_building(target)
    recolor_tile(figure.destination_tile, COLOR_LIGHT_BLUE)
    recolor_tile(m.destination, COLOR_BLUE)
    draw_target_figure(int(figure.target_figure_id))
}

function recolor_tile(tile : Tile; mask : uint) {
    draw_map_tile(grid_value(tile, GridId.image), pixel(tile), mask, false)
}

function draw_target_building(id : int) {
    if (id <= 0) {
        return
    }
    let b = get_building(id).main
    if (b == null || b.state != BuildingState.valid) {
        return
    }
    let far = int(b.size) - 1
    let corners = fixed_array(int2(0, far), int2(0, 0), int2(far, 0), int2(far, far))
    let corner = int2(b.tile.x, b.tile.y) + corners[view_orientation() / 2]
    draw_map_tile(grid_value(b.tile, GridId.image), pixel(Tile(corner.x, corner.y)), COLOR_LIGHT_RED, true)
}

function draw_target_figure(id : int) {
    if (id > 0 && !get_figure(id).is_dead) {
        draw_tile_box(pixel(get_figure(id).tile), COLOR_YELLOW, COLOR_FONT_YELLOW)
    }
}

function draw_home_slot(f : Figure; home : int) {
    let at = f.pixel + int2(-10, -60)
    let color = home > 0 ? COLOR_WHITE : COLOR_LIGHT_RED
    draw_map_number(home, at, Font.small_outlined, color)
    draw_map_text(":", at + int2(20, 0), Font.small_outlined, color)
    draw_map_number(get_building(home).figure_slot(f), at + int2(28, 0), Font.small_outlined, color)
}
