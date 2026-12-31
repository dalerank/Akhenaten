module water_overlays

require engine_natives
require game/debug/tile_marks

let SCREEN_LEFT = 10
let SCREEN_TOP = 30
let CYCLES_IN_A_YEAR = 392
let FLOOD_NEAR = 28
let ROW_STEP = 10

[debug_overlay]
function canals(tile : Tile; pixel : int2) {
    let canal = grid_value(tile, GridId.aqueduct)
    if (canal != 0) {
        show_value(pixel, canal, COLOR_GREEN)
    }
}

[debug_overlay]
function irrigation_value(tile : Tile; pixel : int2) {
    let irrigation = grid_value(tile, GridId.irrigation_value)
    if (irrigation != 0) {
        show_value(pixel, irrigation, amount_color(irrigation, 5, 10))
    }
}

[debug_overlay]
function floodplain_shore(tile : Tile; pixel : int2) {
    let shore = grid_value(tile, GridId.floodplain_flood_shore)
    if (shore != 0) {
        draw_map_number(shore, pixel + int2(15, 15), Font.small_outlined, COLOR_WHITE)
        show_wireframe(pixel, HALF_SEEN)
    }
}

[debug_overlay]
function river_shore(tile : Tile; pixel : int2) {
    if (tile.has_terrain(TERRAIN_SHORE)) {
        draw_map_number(1, pixel + int2(15, 15), Font.small_plain, COLOR_WHITE)
        show_wireframe(pixel, HALF_SEEN)
    }
}

[debug_overlay]
function flood_order(tile : Tile; pixel : int2) {
    let row = grid_value(tile, GridId.floodplain_row)
    if (row < 128) {
        show_value(pixel, row, COLOR_LIGHT_RED)
    }
}

struct FloodRows {
    at : int2
    indent : int

    function show(name : string; value : int) {
        draw_map_text(name, at, Font.small_outlined, COLOR_WHITE)
        draw_map_number(value, at + int2(indent, 0), Font.small_outlined, COLOR_WHITE)
        at.y += ROW_STEP
    }
}

function flood_rows(top, indent : int) : FloodRows {
    return FloodRows(at = int2(SCREEN_LEFT, top), indent = indent)
}

function draw_cycle(cycle : int; color : uint) {
    draw_map_text(",", int2(SCREEN_LEFT + cycle, SCREEN_TOP + 15), Font.small_plain, color)
}

function within(cycle, first, last : int) : bool {
    return cycle > first && cycle < last
}

function within_any_year(cycle, first, last : int) : bool {
    return (within(cycle, first, last)
        || within(cycle, first - CYCLES_IN_A_YEAR, last - CYCLES_IN_A_YEAR)
        || within(cycle, first + CYCLES_IN_A_YEAR, last + CYCLES_IN_A_YEAR))
}

function draw_flood_year(first, last, period : int) {
    let first_cycle = first % CYCLES_IN_A_YEAR
    let last_cycle = last % CYCLES_IN_A_YEAR
    for (cycle in range(CYCLES_IN_A_YEAR)) {
        draw_cycle(cycle - 1, 0u)
    }
    for (cycle in range(CYCLES_IN_A_YEAR)) {
        draw_cycle(cycle, COLOR_WHITE)
        if (within_any_year(cycle, first_cycle - FLOOD_NEAR, last_cycle + FLOOD_NEAR)) {
            draw_cycle(cycle, COLOR_FONT_ORANGE_LIGHT)
        }
        if (within_any_year(cycle, first_cycle, last_cycle)) {
            draw_cycle(cycle, COLOR_RED)
        }
        if (within(cycle, first + period, last - period)) {
            draw_cycle(cycle, COLOR_GREEN)
        }
    }
}

[debug_overlay]
function flood_order() {
    var flood & = unsafe(floods())
    let current = flood_cycle()
    let first = flood_start_cycle()
    let last = flood_end_cycle()
    let period = int(flood.debug_year_period > 0 ? flood_next_period() : flood_period())
    draw_flood_year(first, last, period)

    let now = int2(SCREEN_LEFT + current % CYCLES_IN_A_YEAR, SCREEN_TOP + 15)
    draw_map_text(",", now, Font.small_outlined, COLOR_FONT_YELLOW)
    draw_map_text("'", now + int2(0, 10), Font.small_outlined, COLOR_FONT_YELLOW)
    draw_map_text("{float(current):.2f}", now + int2(5, 10), Font.small_outlined, COLOR_WHITE)
    draw_map_text(":", now + int2(54, 10), Font.small_outlined, COLOR_WHITE)
    draw_map_number(int(flood.state), now + int2(59, 10), Font.small_outlined, COLOR_WHITE)

    var rows = flood_rows(65, 60)
    rows.show("debug:", flood.debug_year_period)
    rows.show("ftick:", flood.fticks)

    let subcycle_at = int2(SCREEN_LEFT + 105, 95)
    draw_map_text("/", subcycle_at, Font.small_outlined, COLOR_WHITE)
    draw_map_number(flood_subcycle(), subcycle_at + int2(10, 0), Font.small_outlined, COLOR_WHITE)
    rows = flood_rows(95, 75)
    rows.show("CURRENT:", current)
    rows.indent = 60
    rows.show("t-49:", first - 49)
    rows.show("t-28:", first - 28)
    rows.show("  START", first)
    rows.show("rest:", first + period)
    rows.show("retract:", last - period)
    rows.show("    END", last)
    rows.show("t+23:", last + 23)
    rows.show("t+28:", last + 28)

    rows = flood_rows(195, 100)
    rows.show("season_initial:", flood.season_initial)
    rows.show("duration_initial:", flood.duration_initial)
    rows.show("quality_initial:", flood.quality_initial)
    rows.show("season:", flood.season)
    rows.show("duration:", flood.duration)
    rows.show("quality:", flood.quality_current)
    rows.show("(unk00):", flood.unk00)
    rows.show("quality_next:", flood.quality_next)
    rows.show("quality_last:", flood.quality_last)

    rows = flood_rows(295, 150)
    rows.show("progress:", flood.flood_progress)
    rows.show("season_month:", flood.season_month)
    rows.show("state:", int(flood.state))
    rows.show("width:", flood.floodplain_width)
    rows.show("hasplains:", flood.has_floodplains ? 1 : 0)
    rows.show("force_inundation:", flood.force_inundation)
    rows.show("flood_progress_tick:", flood.flood_progress_tick)
    rows.show("target_progress:", flood.flood_progress_target)
}
