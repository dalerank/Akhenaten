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

function second_gate_part(p : PlannerPreview) : GatePart {
    let view = camera_orientation() / 2
    let first = gate_part(p.tile.shifted(settings.first_offset[view]), view)
    let second = gate_part(p.tile.shifted(settings.second_offset[view]), (view + 1) % 4)
    if (first.road != second.road) {
        return first.road ? first : second
    }
    if (first.road && second.road) {
        return p.road_orientation == 2 ? second : first
    }
    if (second.free) {
        return second
    }
    return first.free ? first : GatePart(tile = Tile(0, 0), orientation = -1)
}

function is_gate_road(tile, main, second : Tile) : bool {
    return tile == main || tile == second
}

function footprint_score(origin, main, second : Tile) : int {
    var score = origin.gatehouse_orientation() > 0 ? 10 : 0
    for (dy in range(2)) {
        for (dx in range(2)) {
            let tile = Tile(origin.x + dx, origin.y + dy)
            if (!tile.is_gate_road(main, second) && tile.has_terrain(TERRAIN_WALL | TERRAIN_GATEHOUSE)) {
                score += 2
            }
        }
    }
    return score
}

function footprint_origin(main, second : Tile) : Tile {
    let near = Tile(min(main.x, second.x), min(main.y, second.y))
    let back = near.shifted(main.y == second.y ? int2(0, -1) : int2(-1, 0))
    return near.footprint_score(main, second) > back.footprint_score(main, second) ? near : back
}

struct Gatehouse : BuildingBase {
    function gatehouse_config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 218)
            animations.base_n = Anim(pack = Pack.general, id = 218)
            animations.base_second_n = Anim(pack = Pack.general, id = 219)
            animations.base_cover_n = Anim(pack = Pack.general, id = 220)
            animations.base_w = Anim(pack = Pack.general, id = 218, offset = 1)
            animations.base_second_w = Anim(pack = Pack.general, id = 219, offset = 1)
            animations.base_cover_w = Anim(pack = Pack.general, id = 220, offset = 1)
            building_size = 1
            meta.text_id = 90
            meta.help_link = "message_building_defensive_structures"
            fire_risk.set(0)
            flags.no_map_edge_margin = true
            flags.is_wall = true
            flags.is_gatehouse = true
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
        for (dy in range(2)) {
            for (dx in range(2)) {
                let tile = Tile(origin.x + dx, origin.y + dy)
                if (!tile.is_gate_road(p.tile, second)) {
                    let x = tile.x - p.tile.x
                    let y = tile.y - p.tile.y
                    p.draw_ghost(p.pixel + int2((x - y) * settings.tile_half_width, (x + y) * settings.tile_half_height), image)
                }
            }
        }
    }

    function draw_gate_ghost(var p : PlannerPreview; offsets : ViewOffsets) {
        let second = second_gate_part(p)
        if (second.orientation < 0 || is_out_of_money() || !second.free || p.tile.is_blocked_for_building(GATE_BLOCKERS)) {
            self.draw_blocked_parts(p, second)
        } else {
            self.draw_gate(p, second, offsets)
        }
    }

    function ghost_blocked(var p : PlannerPreview) {
        self.draw_blocked_parts(p, second_gate_part(p))
    }
}

struct BrickGate : Gatehouse {
    function brick_gate_config(var p : building_static_params) {
        self.gatehouse_config(p)
        with (p) {
            cost.set(60, 90, 150, 250, 300)
            desirability.step.set(1)
            desirability.step_size.set(1)
            laborers.set(9)
            damage_risk.set(2)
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
        with (p) {
            desirability.value.set(-5)
            desirability.radius.set(5)
        }
    }
}

[building(type=brick_gatehouse)]
struct BrickGatehouse : BrickGate {
    function config(var p : building_static_params) {
        self.brick_gate_config(p)
        with (p) {
            desirability.value.set(-7)
            desirability.radius.set(6)
            flags.is_defense = true
        }
    }
}

[building(type=mud_gatehouse)]
struct MudGatehouse : Gatehouse {
    function config(var p : building_static_params) {
        self.gatehouse_config(p)
        with (p) {
            cost.set(50, 200, 250, 300, 375)
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(2)
            desirability.radius.set(6)
            laborers.set(3)
            damage_risk.set(3, 12, 15, 18, 22)
            flags.is_defense = true
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        self.draw_gate_ghost(p, settings.mud)
    }
}

[building(type=tower_gatehouse)]
struct TowerGatehouse : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 213)
            animations.base = Anim(pack = Pack.general, id = 213)
            animations.base_osiris = Anim(pack = Pack.general, id = 213)
            animations.base_ra = Anim(pack = Pack.general, id = 214)
            animations.base_ptah = Anim(pack = Pack.general, id = 215)
            animations.base_seth = Anim(pack = Pack.general, id = 216)
            animations.base_bast = Anim(pack = Pack.general, id = 217)
            info_title_id = "#tower_gatehouse"
            building_size = 2
            meta.text_id = 90
            meta.help_link = "message_building_defensive_structures"
            cost.set(200, 300, 400, 500, 600)
            desirability.value.set(4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(6)
            fire_risk.set(0)
            damage_risk.set(2)
            flags.no_map_edge_margin = true
            flags.is_defense = true
            flags.is_wall = true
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
}

[building(type=decorative_gatehouse)]
struct DecorativeGatehouse : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 218)
            animations.tower_ra = Anim(pack = Pack.general, id = 213)
            animations.tower_seth = Anim(pack = Pack.general, id = 214)
            animations.tower_bast = Anim(pack = Pack.general, id = 215)
            animations.tower_ptah = Anim(pack = Pack.general, id = 216)
            animations.tower_osiris = Anim(pack = Pack.general, id = 217)
            animations.gate_back = Anim(pack = Pack.general, id = 219)
            animations.gate_front = Anim(pack = Pack.general, id = 218)
            animations.arch = Anim(pack = Pack.general, id = 220)
            building_size = 2
            fire_proof = true
            meta.text_id = 168
            meta.help_link = "message_building_defensive_structures"
            cost.set(80, 320, 400, 480, 600)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(0)
            fire_risk.set(0)
            damage_risk.set(0)
            flags.allow_rotate = true
            flags.is_defense = true
            flags.is_wall = true
            flags.is_gatehouse = true
        }
        var gate & = unsafe(p.decorative_gatehouse())
        gate.parts.add_part(0, "first tower", int2(0, 0), 2, false)
        gate.parts.add_part(1, "gate, left half", int2(0, 2), 1, true)
        gate.parts.add_part(2, "gate, right half", int2(1, 2), 1, true)
        gate.parts.add_part(3, "second tower", int2(0, 3), 2, false)

        gate.views.add_view(0, "map from the north, gate along y", int4(0, 1, 2, 3), 1, int2(-1, -65))
        gate.views.add_view(1, "map from the north, gate along x", int4(0, 1, 2, 3), 0, int2(12, -64))
        gate.views.add_view(2, "map from the east, gate along y", int4(0, 2, 1, 3), 0, int2(12, -64))
        gate.views.add_view(3, "map from the east, gate along x", int4(3, 1, 2, 0), 1, int2(-1, -65))
        gate.views.add_view(4, "map from the south, gate along y", int4(3, 2, 1, 0), 1, int2(-1, -65))
        gate.views.add_view(5, "map from the south, gate along x", int4(3, 2, 1, 0), 0, int2(12, -64))
        gate.views.add_view(6, "map from the west, gate along y", int4(3, 1, 2, 0), 0, int2(12, -64))
        gate.views.add_view(7, "map from the west, gate along x", int4(0, 2, 1, 3), 1, int2(-1, -65))

        gate.towers.add_tower(God.god_osiris, "tower_osiris")
        gate.towers.add_tower(God.god_ra, "tower_ra")
        gate.towers.add_tower(God.god_ptah, "tower_ptah")
        gate.towers.add_tower(God.god_seth, "tower_seth")
        gate.towers.add_tower(God.god_bast, "tower_bast")
    }
}

function add_part(var parts : gatehouse_part_list; index : int; about : string; at : int2; tiles : int; is_road : bool) {
    var row & = unsafe(parts.add())
    with (row) {
        part = int8(index)
        hint = about
        x = int8(at.x)
        y = int8(at.y)
        size = int8(tiles)
        road = is_road
    }
}

function add_view(var views : gatehouse_view_list; index : int; about : string; parts : int4; image : int; arch_pos : int2) {
    var row & = unsafe(views.add())
    with (row) {
        facing = int8(index)
        hint = about
        order.push(int8(parts.x))
        order.push(int8(parts.y))
        order.push(int8(parts.z))
        order.push(int8(parts.w))
        image_offset = int8(image)
        arch = arch_pos
    }
}

function add_tower(var towers : gatehouse_tower_list; tower_god : God; tower_anim : string) {
    var row & = unsafe(towers.add())
    with (row) {
        god = tower_god
        anim = tower_anim
    }
}
