module gatehouses

require building_base
require building_config
require ghost_tiles

let GATE_BLOCKERS = TERRAIN_NOT_CLEAR & ~TERRAIN_ROAD
let WALL_GAP_BLOCKERS = TERRAIN_ALL & ~TERRAIN_WALL

struct ViewOffsets {
    main : int2[7]
    second : int2[7]
}

struct Config {
    first_offset : int2[4] = fixed_array(int2(0, -1), int2(0, -1), int2(0, 1), int2(0, 1))
    second_offset : int2[4] = fixed_array(int2(1, 0), int2(1, 0), int2(1, 0), int2(-1, 0))
    footprint : int2[4] = fixed_array(int2(0, 0), int2(1, 0), int2(0, 1), int2(1, 1))
    neighbours : int2[4] = fixed_array(int2(1, 0), int2(-1, 0), int2(0, 1), int2(0, -1))
    road_images : string[4] = fixed_array("base_n", "base_w", "base_second_n", "base_second_w")
    side_images : string[2] = fixed_array("base_cover_n", "base_cover_w")
    tile_half_width : int = 30
    tile_half_height : int = 15
    brick : ViewOffsets = ViewOffsets(
        main = fixed_array(int2(-55, 20), int2(-55, -35), int2(-55, -35), int2(-60, -40), int2(0), int2(0), int2(0)),
        second = fixed_array(int2(35, 65), int2(5, -70), int2(-200, -55), int2(-180, 46), int2(0), int2(0), int2(0)))
    mud : ViewOffsets = ViewOffsets(
        main = fixed_array(int2(0, 0), int2(0, 2), int2(-28, -14), int2(0, 0), int2(0, 0), int2(-28, -15), int2(-28, -15)),
        second = fixed_array(int2(28, -15), int2(28, 15), int2(0, 0), int2(28, -15), int2(28, -15), int2(0, -2), int2(0, -2)))
}

let settings = Config()

struct GatePart {
    tile : Tile
    orientation : int
    free : bool
    road : bool
}

function shifted(tile : Tile; offset : int2) : Tile {
    return Tile(tile.x + offset.x, tile.y + offset.y)
}

function gate_part(tile : Tile; orientation : int) : GatePart {
    let free = !tile.is_blocked_for_building(GATE_BLOCKERS)
    return GatePart(tile = tile, orientation = orientation, free = free, road = free && tile.has_terrain(TERRAIN_ROAD))
}

function second_gate_part(tile : Tile) : GatePart {
    let view = camera_orientation() / 2
    let first = gate_part(tile.shifted(settings.first_offset[view]), view)
    let second = gate_part(tile.shifted(settings.second_offset[view]), (view + 1) % 4)
    if (first.road != second.road) {
        return first.road ? first : second
    }
    if (first.road && second.road) {
        return city_planner().road_orientation == 2 ? second : first
    }
    if (second.free) {
        return second
    }
    return first.free ? first : GatePart(tile = Tile(), orientation = -1)
}

function is_gate_road(tile, main, second : Tile) : bool {
    return tile == main || tile == second
}

function footprint_score(origin, main, second : Tile) : int {
    if (!origin.is_site_inside(2)) {
        return -1
    }
    var score = origin.gatehouse_orientation() > 0 ? 10 : 0
    for (offset in settings.footprint) {
        let tile = origin.shifted(offset)
        if (!tile.is_gate_road(main, second) && tile.has_terrain(TERRAIN_WALL | TERRAIN_GATEHOUSE)) {
            score += 2
        }
    }
    return score
}

function footprint_origin(main, second : Tile) : Tile {
    let near = Tile(min(main.x, second.x), min(main.y, second.y))
    let back = near.shifted(main.y == second.y ? int2(0, -1) : int2(-1, 0))
    let back_score = back.footprint_score(main, second)
    return back_score >= 0 && back_score >= near.footprint_score(main, second) ? back : near
}

function find_second_tile(main : Tile) : Tile {
    for (offset in settings.neighbours) {
        let tile = main.shifted(offset)
        if (tile.has_terrain(TERRAIN_GATEHOUSE)
            && Tile(min(main.x, tile.x), min(main.y, tile.y)).gatehouse_orientation() > 0) {
            return tile
        }
    }
    return Tile()
}

function show_gate(gate : Building) {
    let part_id = int(gate.next_part_building_id)
    let second = part_id > 0 ? get_building(part_id).tile : find_second_tile(gate.tile)
    if (!second.valid) {
        return
    }
    let turn = (camera_orientation() / 2 + (gate.tile.y == second.y ? 1 : 0)) % 4
    let side_image = gate.params().first_image(settings.side_images[turn % 2])
    set_tile_image(gate.tile, gate.params().first_image(settings.road_images[turn]))
    set_tile_image(second, gate.params().first_image(settings.road_images[(turn + 2) % 4]))

    let origin = footprint_origin(gate.tile, second)
    for (offset in settings.footprint) {
        let tile = origin.shifted(offset)
        if (!tile.is_gate_road(gate.tile, second) && tile.has_terrain(TERRAIN_GATEHOUSE)) {
            set_tile_image(tile, side_image)
        }
    }
}

function link_gate(var gate, second : Building) {
    gate.next_part_building_id = second.id
    second.prev_part_building_id = gate.id
    second.next_part_building_id = uint16(0)
}

[script_call]
function claim_gatehouse_footprint(part_id, second_id : int) {
    let part & = unsafe(get_building(part_id))
    let second & = unsafe(get_building(second_id))
    let gate & = unsafe(get_building(int(part.prev_part_building_id) == 0 ? part_id : second_id))
    let origin = footprint_origin(part.tile, second.tile)
    for (offset in settings.footprint) {
        let tile = origin.shifted(offset)
        let is_road = tile.is_gate_road(part.tile, second.tile)
        let owner = tile.building_id()
        if (is_road || owner == 0 || owner == part_id || owner == second_id) {
            let road = is_road || tile.has_terrain(TERRAIN_ROAD) ? TERRAIN_ROAD : 0
            let claimant = tile == second.tile ? second_id : int(gate.id)
            get_building(claimant).cover_tile(tile, 0, TERRAIN_GATEHOUSE | TERRAIN_BUILDING | road)
        }
    }
    gate.show_gate()
    origin.update_area_walls(2)
}

struct Gatehouse : BuildingBase {
    function gatehouse_config(var p : building_static_params) {
        p {
            building_size = 1
            fire_risk = 0

            meta { text_id = 90; help_link = "message_building_defensive_structures" }
            flags { no_map_edge_margin = true; is_wall = true; is_gatehouse = true }

            animations {
                Anim preview { pack = Pack.general; id = 218 }
                Anim base_n { pack = Pack.general; id = 218 }
                Anim base_second_n { pack = Pack.general; id = 219 }
                Anim base_cover_n { pack = Pack.general; id = 220 }
                Anim base_w { pack = Pack.general; id = 218; offset = 1 }
                Anim base_second_w { pack = Pack.general; id = 219; offset = 1 }
                Anim base_cover_w { pack = Pack.general; id = 220; offset = 1 }
            }
        }
    }

    function draw_blocked_parts(var p : PlannerPreview; second : GatePart) {
        let fully_blocked = is_out_of_money()
        if (second.orientation < 0) {
            p.draw_tile(p.tile, true)
            p.draw_tile(p.tile.shifted(int2(0, -1)), true)
            return
        }
        p.draw_tile(p.tile, fully_blocked || p.tile.is_blocked_for_building(GATE_BLOCKERS))
        p.draw_tile(second.tile, fully_blocked || !second.free)
    }

    function draw_gate(var p : PlannerPreview; second : GatePart; offsets : ViewOffsets) {
        let view = camera_orientation() / 2 + second.orientation
        let main_pixel = p.pixel + offsets.main[view]
        let second_pixel = p.pixel + offsets.second[view]
        if (second.orientation == 0 || second.orientation == 2) {
            p.draw_ghost(second_pixel, building_params(p.building_type).first_image("base_second_n"))
            p.draw_ghost(main_pixel, building_params(p.building_type).first_image("base_n"))
            self.draw_covers(p, second.tile, "base_cover_n")
        } else {
            p.draw_ghost(main_pixel, building_params(p.building_type).first_image("base_second_w"))
            p.draw_ghost(second_pixel, building_params(p.building_type).first_image("base_w"))
            self.draw_covers(p, second.tile, "base_cover_w")
        }
    }

    function draw_covers(var p : PlannerPreview; second : Tile; key : string) {
        let origin = footprint_origin(p.tile, second)
        let image = building_params(p.building_type).first_image(key)
        for (offset in settings.footprint) {
            let tile = origin.shifted(offset)
            if (!tile.is_gate_road(p.tile, second)) {
                let x = tile.x - p.tile.x
                let y = tile.y - p.tile.y
                p.draw_ghost(p.pixel + int2((x - y) * settings.tile_half_width, (x + y) * settings.tile_half_height), image)
            }
        }
    }

    function draw_gate_ghost(var p : PlannerPreview; offsets : ViewOffsets) {
        let second = second_gate_part(p.tile)
        if (second.orientation < 0 || is_out_of_money() || !second.free || p.tile.is_blocked_for_building(GATE_BLOCKERS)) {
            self.draw_blocked_parts(p, second)
        } else {
            self.draw_gate(p, second, offsets)
        }
    }

    function ghost_blocked(var p : PlannerPreview) {
        self.draw_blocked_parts(p, second_gate_part(p.tile))
    }

    function on_create(value : int) {
        b.orientation = value
    }

    function on_place(orientation, style : int) {
        b.base_on_place(orientation, style)

        let part = second_gate_part(b.tile)
        var second & = unsafe(add_building(b.building_type, part.tile))
        if (b.tile.x == part.tile.x ? b.tile.y < part.tile.y : b.tile.y == part.tile.y && b.tile.x < part.tile.x) {
            second.link_gate(*b)
        } else {
            (*b).link_gate(second)
        }
        b.orientation = part.orientation
        claim_gatehouse_footprint(int(b.id), int(second.id))
        update_land_and_wall_routes()
    }

    function update_map_orientation(orientation : int) {
        if (int(b.prev_part_building_id) == 0) {
            (*b).show_gate()
        }
    }

    function spawn_figure() {
        var gate = building_at(int(b.main.id))
        if (gate == null) {
            return
        }
        gate.check_labor_problem()
        if ((*gate).road_access_tile().valid) {
            gate.common_spawn_labor_seeker(int(gate.params().min_houses_coverage))
        }
    }
}

struct BrickGate : Gatehouse {
    function brick_gate_config(var p : building_static_params) {
        self.gatehouse_config(p)
        p {
            cost = (60, 90, 150, 250, 300)
            laborers = 9
            damage_risk = 2

            desirability { step = 1; step_size = 1 }
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        self.draw_gate_ghost(p, settings.brick)
    }
}

[building(type=gatehouse)]
struct StrongGatehouse : BrickGate {
    function config(var p : building_static_params) {
        self.brick_gate_config(p)
        p {
            desirability { value = -5; radius = 5 }
        }
    }
}

[building(type=brick_gatehouse)]
struct BrickGatehouse : BrickGate {
    function config(var p : building_static_params) {
        self.brick_gate_config(p)
        p {
            flags { is_defense = true }
            desirability { value = -7; radius = 6 }
        }
    }
}

[building(type=mud_gatehouse)]
struct MudGatehouse : Gatehouse {
    function config(var p : building_static_params) {
        self.gatehouse_config(p)
        p {
            cost = (50, 200, 250, 300, 375)
            laborers = 3
            damage_risk = (3, 12, 15, 18, 22)

            flags { is_defense = true }
            desirability { value = -6; step = 1; step_size = 2; radius = 6 }
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        self.draw_gate_ghost(p, settings.mud)
    }
}

[building(type=tower_gatehouse)]
struct TowerGatehouse : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (200, 300, 400, 500, 600)
            laborers = 6
            fire_risk = 0
            damage_risk = 2
            info_title_id = "#tower_gatehouse"

            meta { text_id = 90; help_link = "message_building_defensive_structures" }
            flags { no_map_edge_margin = true; is_defense = true; is_wall = true }
            desirability { value = 4; step = 1; step_size = 1; radius = 3 }

            animations {
                Anim preview { pack = Pack.general; id = 213 }
                Anim base { pack = Pack.general; id = 213 }
                Anim base_osiris { pack = Pack.general; id = 213 }
                Anim base_ra { pack = Pack.general; id = 214 }
                Anim base_ptah { pack = Pack.general; id = 215 }
                Anim base_seth { pack = Pack.general; id = 216 }
                Anim base_bast { pack = Pack.general; id = 217 }
            }
        }
    }

    function gate_orientation(p : PlannerPreview; tile : Tile) : int {
        return tile.adjacent_building_orientation(building_params(p.building_type).building_size, BuildingType.mud_gatehouse)
    }

    function draw_tower(var p : PlannerPreview) {
        let size = building_params(p.building_type).building_size
        let orientation = self.gate_orientation(p, p.tile)
        if (orientation < 0 || p.tile.is_footprint_blocked(size, WALL_GAP_BLOCKERS)) {
            p.draw_footprint(p.tile, size, WALL_GAP_BLOCKERS, orientation < 0)
            return
        }
        let image = building_params(p.building_type).first_image("base")
        p.update_tiles(orientation == 0 || orientation == 2 ? image + 1 : image)
        p.draw_tiles()
    }

    function ghost_preview(var p : PlannerPreview) {
        self.draw_tower(p)
    }

    function ghost_blocked(var p : PlannerPreview) {
        self.draw_tower(p)
    }

    function can_place(var p : PlannerPreview) {
        if (self.gate_orientation(p, p.drag_start) < 0) {
            p.state = CAN_NOT_PLACE
        }
    }

    function on_create(value : int) {
        b.base_on_create(value)
        let side = b.tile.adjacent_building_orientation(int(b.size), BuildingType.mud_gatehouse)
        b.orientation = side == 0 || side == 2 ? 1 : 0
    }

    function on_place_update_tiles(orientation, style : int) {
        b.base_on_place_update_tiles(orientation, style)
        self.update_map_orientation(orientation)
    }

    function update_map_orientation(orientation : int) {
        let turned = (orientation / 2 + int(b.orientation)) % 2
        (*b).place_tiles(b.params().first_image("base") + turned, TERRAIN_BUILDING)
    }
}

[building(type=decorative_gatehouse)]
struct DecorativeGatehouse : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (80, 320, 400, 480, 600)
            laborers = 0
            fire_risk = 0
            damage_risk = 0
            fire_proof = true

            meta { text_id = 168; help_link = "message_building_defensive_structures" }
            flags { allow_rotate = true; is_defense = true; is_wall = true; is_gatehouse = true }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }

            animations {
                Anim preview { pack = Pack.general; id = 218 }
                Anim tower_ra { pack = Pack.general; id = 213 }
                Anim tower_seth { pack = Pack.general; id = 214 }
                Anim tower_bast { pack = Pack.general; id = 215 }
                Anim tower_ptah { pack = Pack.general; id = 216 }
                Anim tower_osiris { pack = Pack.general; id = 217 }
                Anim gate_back { pack = Pack.general; id = 219 }
                Anim gate_front { pack = Pack.general; id = 218 }
                Anim arch { pack = Pack.general; id = 220 }
            }

            decorative_gatehouse {
                parts.add(part = 0, hint = "first tower", x = 0, y = 0, size = 2)
                parts.add(part = 1, hint = "gate, left half", x = 0, y = 2, size = 1, road = true)
                parts.add(part = 2, hint = "gate, right half", x = 1, y = 2, size = 1, road = true)
                parts.add(part = 3, hint = "second tower", x = 0, y = 3, size = 2)

                views.add(facing = 0, hint = "map from the north, gate along y", order = [0, 1, 2, 3], image_offset = 1, arch = (-1, -65))
                views.add(facing = 1, hint = "map from the north, gate along x", order = [0, 1, 2, 3], image_offset = 0, arch = (12, -64))
                views.add(facing = 2, hint = "map from the east, gate along y", order = [0, 2, 1, 3], image_offset = 0, arch = (12, -64))
                views.add(facing = 3, hint = "map from the east, gate along x", order = [3, 1, 2, 0], image_offset = 1, arch = (-1, -65))
                views.add(facing = 4, hint = "map from the south, gate along y", order = [3, 2, 1, 0], image_offset = 1, arch = (-1, -65))
                views.add(facing = 5, hint = "map from the south, gate along x", order = [3, 2, 1, 0], image_offset = 0, arch = (12, -64))
                views.add(facing = 6, hint = "map from the west, gate along y", order = [3, 1, 2, 0], image_offset = 0, arch = (12, -64))
                views.add(facing = 7, hint = "map from the west, gate along x", order = [0, 2, 1, 3], image_offset = 1, arch = (-1, -65))

                towers.add(god = God.god_osiris, anim = "tower_osiris")
                towers.add(god = God.god_ra, anim = "tower_ra")
                towers.add(god = God.god_ptah, anim = "tower_ptah")
                towers.add(god = God.god_seth, anim = "tower_seth")
                towers.add(god = God.god_bast, anim = "tower_bast")
            }
        }
    }
}
