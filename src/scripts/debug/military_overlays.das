module military_overlays

require engine_natives
require game/debug/tile_marks

let LANDING_BY_LAND = 1

function show_marked(pixel : int2; text : string; color : uint) {
    draw_map_image(pack_image(Pack.terrain, 21, 23), pixel, HALF_SEEN)
    draw_map_text(text, pixel + int2(15, 15), Font.small_plain, color)
}

function show_strength(tile : Tile; pixel : int2; grid : GridId; color : uint) {
    let strength = grid_value(tile, grid)
    if (strength != 0) {
        show_marked(pixel, "{strength}", color)
    }
}

[debug_overlay]
function invasion_point(tile : Tile; pixel : int2) {
    let landing = invasion_point(tile)
    if (landing != 0) {
        show_marked(pixel, landing == LANDING_BY_LAND ? "L" : "S", COLOR_RED)
    }
}

[debug_overlay]
function soldier_strength(tile : Tile; pixel : int2) {
    show_strength(tile, pixel, GridId.soldier_strength, COLOR_RED)
}

[debug_overlay]
function enemy_strength(tile : Tile; pixel : int2) {
    show_strength(tile, pixel, GridId.enemy_strength, COLOR_LIGHT_RED)
}

[debug_overlay]
function hyena_strength(tile : Tile; pixel : int2) {
    show_strength(tile, pixel, GridId.hyena_strength, COLOR_WHITE)
}

function spawn_tile(herd : Formation) : Tile {
    return herd.home.valid ? herd.home : herd.tile
}

function herd_around(tile : Tile; first_radius : int = 0) : int {
    var id = next_formation(0)
    while (id != 0) {
        let herd & = unsafe(get_formation(id))
        if (herd.is_herd) {
            let spawn = spawn_tile(herd)
            let radius = int(herd.reseach_radius)
            if (spawn.valid && radius >= first_radius && tile.distance_to(spawn) <= radius) {
                return id
            }
        }
        id = next_formation(id)
    }
    return 0
}

[debug_overlay]
function animal_spawn(tile : Tile; pixel : int2) {
    let herd = herd_around(tile)
    if (herd != 0) {
        draw_map_image(pack_image(Pack.terrain, 21, 0), pixel, COLOR_MASK_GREEN_10)
        draw_map_text("{herd}", pixel + int2(15, 15), Font.small_plain, COLOR_BLACK)
    }
}

[debug_overlay]
function animal_spawn_area() {
    let area = pack_image(Pack.terrain, 21, 0)
    each_visible_tile() $(tile : Tile; pixel : int2) {
        if (herd_around(tile, 1) != 0) {
            draw_map_image(area, pixel, COLOR_MASK_BLUE)
        }
    }
}
