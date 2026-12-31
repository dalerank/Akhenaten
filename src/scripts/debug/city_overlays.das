module city_overlays

require engine_natives
require game/buildings/farm
require game/buildings/statue
require game/buildings/temple_complex_site
require game/debug/tile_marks
require game/figures/architect_walker

let MULTI_TILE_SIZE = 0x0f
let MULTI_TILE_X = 0x07
let MULTI_TILE_Y = 0x38
let MULTI_TILE_XY = 0x3f
let HALF_PROGRESS = 20

function show_number(pixel, offset : int2; value : int; color : uint) {
    draw_map_number(value, pixel + offset, Font.small_outlined, color)
}

function show_named(pixel, offset : int2; name : string; indent, value : int; color : uint) {
    draw_map_text(name, pixel + offset, Font.small_outlined, color)
    show_number(pixel, offset + int2(indent, 0), value, color)
}

function ghost_tile() : int {
    return pack_image(Pack.terrain, 21, 23)
}

[debug_overlay]
function architect_coverage(tile : Tile; pixel : int2) {
    let coverage = grid_value(tile, GridId.architect_coverage)
    if (coverage > 0) {
        show_value(pixel, coverage, coverage >= COVERED_FROM ? COLOR_LIGHT_GREEN : COLOR_LIGHT_RED)
    }
}

[debug_overlay]
function damage(tile : Tile; pixel : int2) {
    let b = tile.building
    if (b != null) {
        show_note(pixel, "f:{int(b.fire_risk)}/d:{int(b.collapse_risk)}")
    }
}

[debug_overlay]
function damage_grid(tile : Tile; pixel : int2) {
    let damage = grid_value(tile, GridId.building_damage)
    if (damage > 0) {
        show_value(pixel, damage, risk_color(damage, 5, 10))
    }
}

[debug_overlay]
function malaria_risk(tile : Tile; pixel : int2) {
    let risk = grid_value(tile, GridId.malaria_risk)
    if (risk > 0) {
        show_value(pixel, risk, risk_color(risk, 30, 60))
    }
    let b = tile.building
    if (b != null && b.malaria_risk > 0) {
        show_note(pixel + int2(0, 10), "b:{b.malaria_risk}")
    }
}

[debug_overlay]
function building(tile : Tile; pixel : int2) {
    let b = tile.building
    if (b == null) {
        return
    }
    if (b.tile == tile) {
        draw_map_ghost(ghost_tile(), pixel, COLOR_MASK_GREEN_30)
    }
    if (is_draw_tile(tile)) {
        let lost = !tile.has_terrain(TERRAIN_BUILDING)
        show_number(pixel, int2(8, 0), int(b.id), lost ? COLOR_LIGHT_RED : COLOR_WHITE)
        show_number(pixel, int2(8, 10), int(b.building_type), lost ? COLOR_LIGHT_RED : COLOR_LIGHT_BLUE)
        if (!b.is_main) {
            draw_map_text("sub", pixel + int2(8, -10), Font.small_outlined, COLOR_RED)
        }
    }
}

[debug_overlay]
function tilesize(tile : Tile; pixel : int2) {
    let part = grid_value(tile, GridId.edge) & MULTI_TILE_XY
    if (!tile.has_terrain(TERRAIN_BUILDING)) {
        if (!is_draw_tile(tile)) {
            show_value(pixel, part, COLOR_LIGHT_BLUE)
        }
        return
    }
    if (!is_draw_tile(tile)) {
        show_value(pixel, part, COLOR_LIGHT_RED)
        return
    }
    show_value(pixel, part, COLOR_GREEN)
    let b = tile.building
    show_number(pixel, int2(38, 10), b != null ? b.size : 0, COLOR_WHITE)
}

[debug_overlay]
function overall_entertainment(tile : Tile; pixel : int2) {
    let b = tile.building
    if (b != null && b.house != null) {
        show_value(pixel, b.house.entertainment, COLOR_LIGHT_BLUE)
    }
}

[debug_overlay]
function labor(tile : Tile; pixel : int2) {
    let b = tile.building
    if (b == null || !is_draw_tile(tile)) {
        return
    }
    let floodplain_farm = b.is_farm && b.tile.has_terrain(TERRAIN_FLOODPLAIN)
    if (b.labor_category == LaborCategory.none && !floodplain_farm) {
        return
    }
    if (b.labor_category != b.expected_labor_category) {
        show_named(pixel, int2(8, 10), "!!", 10, int(b.labor_category), COLOR_RED)
    } else {
        show_number(pixel, int2(8, 10), int(b.labor_category), COLOR_WHITE)
    }
    show_number(pixel, int2(38, 10), b.houses_covered, COLOR_LIGHT_RED)
    show_number(pixel, int2(8, 20), b.num_workers, COLOR_LIGHT_BLUE)
    show_named(pixel, int2(28, 20), ":", 4, b.worker_percentage, COLOR_LIGHT_BLUE)
    if (b.is_farm) {
        show_farm(*b, pixel, floodplain_farm)
    }
    let venue = b.entertainment()
    if (venue != null) {
        show_number(pixel, int2(8, 30), int(venue.juggler_visited), COLOR_GREEN)
        show_number(pixel, int2(38, 30), int(venue.musician_visited), COLOR_GREEN)
        show_number(pixel, int2(8, 40), int(venue.dancer_visited), COLOR_GREEN)
    }
}

function show_farm(farm : Building; pixel : int2; on_floodplain : bool) {
    show_named(pixel, int2(78, 20), "fert.", 40, farm.tile.farm_fertility(), COLOR_FONT_ORANGE_LIGHT)
    show_number(pixel, int2(8, 30), farm.progress, COLOR_GREEN)
    show_named(pixel, int2(48, 30), ":", 4, farm.progress / HALF_PROGRESS, COLOR_GREEN)
    show_named(pixel, int2(78, 30), "exp.", 40, expected_produce(farm), COLOR_GREEN)
    if (on_floodplain) {
        show_number(pixel, int2(8, 40), int(farm.farm().labor_state), COLOR_WHITE)
        show_number(pixel, int2(38, 40), int(farm.farm().labor_days_left), COLOR_WHITE)
    }
}

[debug_overlay]
function monuments(tile : Tile; pixel : int2) {
    let b = tile.building
    let monument = b != null ? monument_data(*b) : null
    if (monument != null) {
        let progress = grid_value(tile, GridId.monuments_progress)
        show_text(pixel, b.valid ? "{int(monument.phase)}[{progress}]" : "{progress}", COLOR_RED)
    }
}

[debug_overlay]
function roads(tile : Tile; pixel : int2) {
    let b = tile.building
    if (b != null && is_draw_tile(tile)) {
        let access = b.road_access
        let color = b.has_road_access ? COLOR_GREEN : COLOR_LIGHT_RED
        show_number(pixel, int2(8, 5), access.x, color)
        show_number(pixel, int2(8, 15), access.y, color)
        if (b.has_road_access) {
            draw_map_ghost(ghost_tile(), access.pixel(), COLOR_MASK_GREEN)
        }
    }
    if (tile.has_terrain(TERRAIN_ROAD | TERRAIN_FERRY_ROUTE)) {
        show_named(pixel, CENTER, "R", 10, grid_value(tile, GridId.road_network), COLOR_WHITE)
    } elif (tile.has_terrain(TERRAIN_SUBMERGED_ROAD)) {
        show_named(pixel, CENTER, "R", 10, grid_value(tile, GridId.road_network), COLOR_LIGHT_BLUE)
    }
}

function show_routing(tile : Tile; pixel : int2; grid : GridId; first_open : int = 0) {
    let value = grid_value(tile, grid)
    show_value(pixel, value, value >= first_open ? COLOR_WHITE : COLOR_LIGHT_RED)
}

[debug_overlay]
function routing_dist(tile : Tile; pixel : int2) {
    show_routing(tile, pixel, GridId.routing_distance, 1)
}

[debug_overlay]
function routing_grid(tile : Tile; pixel : int2) {
    show_routing(tile, pixel, GridId.routing_land_citizen)
}

[debug_overlay]
function routing_noncitizen(tile : Tile; pixel : int2) {
    show_routing(tile, pixel, GridId.routing_land_noncitizen)
}

[debug_overlay]
function routing_amphibia(tile : Tile; pixel : int2) {
    show_routing(tile, pixel, GridId.routing_land_amphibia)
}

[debug_overlay]
function routing_water(tile : Tile; pixel : int2) {
    show_routing(tile, pixel, GridId.routing_tiles_water)
}

function north_tile(tile : Tile) : int2 {
    var at = int2(tile.x, tile.y)
    let size = (grid_value(tile, GridId.bitfields) & MULTI_TILE_SIZE) + 1
    for (_ in range(size)) {
        if ((grid_value(Tile(at.x, at.y), GridId.edge) & MULTI_TILE_X) != 0) {
            at.x--
        }
    }
    for (_ in range(size)) {
        if ((grid_value(Tile(at.x, at.y), GridId.edge) & MULTI_TILE_Y) != 0) {
            at.y--
        }
    }
    return at
}

function is_temple_complex(kind : BuildingType) : bool {
    return (kind == BuildingType.temple_complex_osiris || kind == BuildingType.temple_complex_ra
        || kind == BuildingType.temple_complex_ptah || kind == BuildingType.temple_complex_seth
        || kind == BuildingType.temple_complex_bast)
}

[debug_overlay]
function sprite_frames(tile : Tile; pixel : int2) {
    var b = tile.building
    if (b != null && b.tile == tile) {
        draw_map_ghost(pack_image(Pack.terrain, 20, 3), pixel, COLOR_MASK_GREEN)
    }
    if (b != null && north_tile(b.tile) == int2(tile.x, tile.y)) {
        show_wireframe(pixel, COLOR_MASK_RED)
    }
    let frame = grid_value(tile, GridId.sprite)
    if (frame != 0) {
        show_value(pixel, frame, COLOR_WHITE)
    }
    if (b == null || !is_draw_tile(tile) || b.labor_category == LaborCategory.none) {
        return
    }
    if (is_statue(*b)) {
        show_number(pixel, int2(38, 10), statue_style(int(b.id)), COLOR_WHITE)
    } elif (is_temple_complex(b.building_type)) {
        let complex = data(*b, type<ComplexData>)
        show_number(pixel, int2(38, 10), int(complex.style), COLOR_WHITE)
        show_number(pixel, int2(38, 20), int(complex.upgrades), COLOR_LIGHT_BLUE)
    }
}
