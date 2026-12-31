module land_overlays

require engine_natives
require strings
require game/debug/tile_marks

let POSITION_STEP = 5
let AMOUNT_MEDIUM = 20001
let AMOUNT_HIGH = 40001
let VEGETATION_GROWN = 200

function show_grid(tile : Tile; pixel : int2; grid : GridId; color : uint) {
    let value = grid_value(tile, grid)
    if (value != 0) {
        show_value(pixel, value, color)
    }
}

function show_deposit(tile : Tile; pixel : int2; grid : GridId) {
    let amount = grid_value(tile, grid)
    if (amount > 0) {
        show_value(pixel, amount, amount_color(amount, AMOUNT_MEDIUM, AMOUNT_HIGH))
    }
}

[debug_overlay]
function terrain_bits(tile : Tile; pixel : int2) {
    show_note(pixel, "{uint(grid_value(tile, GridId.terrain)):x}")
}

[debug_overlay]
function terrain_type(tile : Tile; pixel : int2) {
    show_note(pixel, "{uint(grid_value(tile, GridId.terrain)):x}")
}

[debug_overlay]
function height(tile : Tile; pixel : int2) {
    show_text(pixel, "{grid_value(tile, GridId.building_height)}", COLOR_RED)
}

[debug_overlay]
function soil(tile : Tile; pixel : int2) {
    show_grid(tile, pixel, GridId.grid04_8bit, COLOR_LIGHT_RED)
}

[debug_overlay]
function unk_19(tile : Tile; pixel : int2) {
    show_grid(tile, pixel, GridId.grid03_32bit, COLOR_LIGHT_RED)
}

[debug_overlay]
function tile_pos(tile : Tile; pixel : int2) {
    show_wireframe(pixel, HALF_SEEN)
    if (tile.x % POSITION_STEP == 0 && tile.y % POSITION_STEP == 0) {
        let view = int2((tile.x - tile.y) * 30, (tile.x + tile.y) * 15)
        show_text(pixel, "({tile.x},{tile.y})", COLOR_WHITE)
        show_text(pixel + int2(0, 10), "({pixel.x},{pixel.y}) ({view.x},{view.y})", COLOR_BLUE)
    }
}

[debug_overlay]
function tile_toph(tile : Tile; pixel : int2) {
    show_text(pixel, "{image_top_height(grid_value(tile, GridId.image))}", COLOR_WHITE)
}

[debug_overlay]
function tile_random(tile : Tile; pixel : int2) {
    let value = grid_value(tile, GridId.random)
    if (value != 0) {
        show_text(pixel, "{value}", COLOR_LIGHT_BLUE)
    }
}

[debug_overlay]
function image(tile : Tile; pixel : int2) {
    show_value(pixel, grid_value(tile, GridId.image), COLOR_LIGHT_RED)
}

[debug_overlay]
function image_alt(tile : Tile; pixel : int2) {
    let value = uint(grid_value(tile, GridId.image_alt))
    let id = value & 0x00ffffff
    let alpha = value >> 24u
    if (id != 0u && alpha != 0u) {
        draw_map_text("{int(id)}({int(alpha)})", pixel + CENTER, Font.small_outlined, COLOR_LIGHT_RED)
    }
}

[debug_overlay]
function moisture(tile : Tile; pixel : int2) {
    let value = grid_value(tile, GridId.moisture)
    if ((value & MOISTURE_GRASS) != 0) {
        show_value(pixel, value, COLOR_WHITE)
    } elif ((value & MOISTURE_TRANSITION) != 0) {
        show_value(pixel, value, COLOR_LIGHT_BLUE)
    } elif ((value & MOISTURE_SHORE_TALLGRASS) != 0) {
        show_value(pixel, value, COLOR_GREEN)
    }
}

[debug_overlay]
function grass_level(tile : Tile; pixel : int2) {
    let level = grass_level(tile)
    if (level != 0) {
        show_value(pixel, level, COLOR_GREEN)
    }
}

[debug_overlay]
function vegetation_growth(tile : Tile; pixel : int2) {
    if (tile.has_terrain(TERRAIN_MARSHLAND | TERRAIN_TREE)) {
        let growth = grid_value(tile, GridId.vegetation_growth)
        show_value(pixel, growth, growth < VEGETATION_GROWN ? COLOR_LIGHT_RED : COLOR_LIGHT_BLUE)
    }
}

[debug_overlay]
function marshland(tile : Tile; pixel : int2) {
    if (tile.has_terrain(TERRAIN_MARSHLAND)) {
        show_value(pixel, 1, COLOR_LIGHT_RED)
    }
}

[debug_overlay]
function desirability(tile : Tile; pixel : int2) {
    show_grid(tile, pixel, GridId.desirability, COLOR_LIGHT_RED)
}

[debug_overlay]
function gardens(tile : Tile; pixel : int2) {
    if (tile.has_terrain(TERRAIN_GARDEN)) {
        let value = max(grid_value(tile, GridId.garden_value), 1)
        draw_map_number(value, pixel + int2(8, 5), Font.small_outlined, COLOR_GREEN)
        draw_map_number(grid_value(tile, GridId.garden_decay), pixel + int2(8, 15), Font.small_outlined, COLOR_LIGHT_RED)
    }
}

[debug_overlay]
function grass_soil_depletion(tile : Tile; pixel : int2) {
    let fertility = grid_value(tile, GridId.soil_fertility)
    if (fertility == 0) {
        return
    }
    let best = grid_value(tile, GridId.floodplain_max_fertile)
    if (fertility == best || tile.has_terrain(TERRAIN_MEADOW)) {
        show_value(pixel - int2(0, 5), fertility, COLOR_LIGHT_GREEN)
    } else {
        show_value(pixel - int2(0, 5), fertility, COLOR_LIGHT_BLUE)
        show_value(pixel + int2(0, 5), fertility - best, COLOR_LIGHT_RED)
    }
}

[debug_overlay]
function grass_flood_flags(tile : Tile; pixel : int2) {
    let flooded = tile.has_terrain(TERRAIN_WATER)
    let built = tile.has_terrain(TERRAIN_BUILDING) ? 1 : 0
    let occupied = grid_value(tile, GridId.building) > 0
    if (tile.has_terrain(TERRAIN_FLOODPLAIN)) {
        if (tile.has_terrain(flooded ? TERRAIN_SUBMERGED_ROAD : TERRAIN_ROAD)) {
            show_value(pixel, built, flooded ? 0xff777777 : 0xffffffff)
        } elif (occupied) {
            show_value(pixel, built, flooded ? 0xff550000 : 0xffaa0000)
        }
    }
    if (tile.has_terrain(TERRAIN_CANAL)) {
        show_value(pixel, grid_value(tile, GridId.aqueduct), flooded ? 0xff557777 : 0xff5577ff)
    } elif (tile.has_terrain(TERRAIN_IRRIGATION_RANGE)) {
        show_value(pixel, built, flooded ? 0xff007777 : 0xff00ffff)
    }
}

[debug_overlay]
function sandstone(tile : Tile; pixel : int2) {
    show_deposit(tile, pixel, GridId.sandstone)
}

[debug_overlay]
function stone(tile : Tile; pixel : int2) {
    show_deposit(tile, pixel, GridId.stone)
}

[debug_overlay]
function limestone(tile : Tile; pixel : int2) {
    show_deposit(tile, pixel, GridId.limestone)
}

[debug_overlay]
function granite(tile : Tile; pixel : int2) {
    show_deposit(tile, pixel, GridId.granite)
}

[debug_overlay]
function golden(tile : Tile; pixel : int2) {
    show_deposit(tile, pixel, GridId.golden)
}

[debug_overlay]
function clay(tile : Tile; pixel : int2) {
    show_deposit(tile, pixel, GridId.clay)
}

[debug_overlay]
function copper(tile : Tile; pixel : int2) {
    show_deposit(tile, pixel, GridId.copper)
}

[debug_overlay]
function gems(tile : Tile; pixel : int2) {
    show_deposit(tile, pixel, GridId.gems)
}
