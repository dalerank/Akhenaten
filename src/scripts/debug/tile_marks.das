module tile_marks

require engine_natives

let CENTER = int2(15, 10)
let HALF_SEEN = 0x80000000
let DRAW_TILE = 0x40

function is_draw_tile(tile : Tile) : bool {
    return (grid_value(tile, GridId.edge) & DRAW_TILE) != 0
}

function show_value(pixel : int2; value : int; color : uint) {
    draw_map_number(value, pixel + CENTER, Font.small_outlined, color)
}

function show_text(pixel : int2; text : string; color : uint) {
    draw_map_text(text, pixel + CENTER, Font.small_plain, color)
}

function show_note(pixel : int2; text : string) {
    draw_map_text(text, pixel + CENTER, Font.small_plain, COLOR_LIGHT_BLUE, 0.5)
}

function show_wireframe(pixel : int2; mask : uint) {
    draw_map_image(pack_image(Pack.terrain, 41, 3), pixel, mask)
}

function risk_color(value, medium, high : int) : uint {
    return value < medium ? COLOR_LIGHT_GREEN : value < high ? COLOR_YELLOW : COLOR_LIGHT_RED
}

function amount_color(value, medium, high : int) : uint {
    return value >= high ? COLOR_LIGHT_GREEN : value >= medium ? COLOR_YELLOW : COLOR_LIGHT_RED
}
