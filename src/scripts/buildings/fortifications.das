module fortifications

require building_base
require building_config
require ../figures/walker_actions.das

let WALL_BLOCKERS = (TERRAIN_TREE | TERRAIN_ROCK | TERRAIN_WATER | TERRAIN_BUILDING | TERRAIN_SHRUB | TERRAIN_GARDEN
    | TERRAIN_ROAD | TERRAIN_CANAL | TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP | TERRAIN_RUBBLE | TERRAIN_FLOODPLAIN
    | TERRAIN_MARSHLAND | TERRAIN_DIKE | TERRAIN_ORE | TERRAIN_DUNE | TERRAIN_DEEPWATER | TERRAIN_ROCK_NEAR_MONUMENT)

struct Config {
    empty_land_border : int = 4
    joined_walls_size : int = 5
}

let settings = Config()

function can_take_wall(tile : Tile) : bool {
    return (tile.inside() && !tile.has_terrain(WALL_BLOCKERS) && tile.figure_id() == 0
        && !tile.is_breeding_ground() && tile.is_explored())
}

function wall_end(start, pointed : Tile) : Tile {
    let dx = pointed.x - start.x
    let dy = pointed.y - start.y
    return (abs(dx) > abs(dy)
        ? Tile(pointed.x, start.y + clamp(dy, -1, 1))
        : Tile(start.x + clamp(dx, -1, 1), pointed.y))
}

function add_wall(tile : Tile; wall : BuildingType; is_planned : bool) : bool {
    let is_new = !tile.has_terrain(TERRAIN_WALL)
    tile.lay_wall()
    if (is_planned) {
        tile.paint_walls(wall)
        return is_new
    }
    if (is_new || tile.wall_type == BuildingType.none) {
        tile.set_wall_type(wall)
    }
    tile.paint_walls(BuildingType.none)
    return is_new
}

function build_walls(var p : PlannerPreview; is_planned : bool) {
    restore_map_before_build(false)
    let start = p.drag_start
    let end = start.wall_end(p.tile)
    let first = Tile(min(start.x, end.x), min(start.y, end.y))
    let last = Tile(max(start.x, end.x), max(start.y, end.y))
    var built = 0
    for (y in range(first.y, last.y + 1)) {
        for (x in range(first.x, last.x + 1)) {
            let tile = Tile(x, y)
            if (tile.can_take_wall() && tile.add_wall(p.building_type, is_planned)) {
                built++
            }
        }
    }
    let border = settings.empty_land_border
    update_empty_land_images(Tile(first.x - border, first.y - border), Tile(last.x + border, last.y + border))
    if (built > 0 && !is_planned) {
        update_land_and_wall_routes()
    }
    p.items = built
}

struct Wall : BuildingBase {
    function wall_config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (7, 12, 25, 40, 70)

            flags { is_wall = true; is_defense = true }
            desirability { value = -3; step = 3; step_size = 3; radius = 3 }
            planner_update_rule { is_draggable = true }

            animations {
                Anim preview { pack = Pack.general; id = 138; offset = 27 }
                Anim base { pack = Pack.general; id = 138 }
            }
        }
    }

    function construction_update(var p : PlannerPreview) {
        p.build_walls(true)
    }

    function construction_place(var p : PlannerPreview) {
        p.build_walls(false)
    }
}

[building(types=(brick_wall, wall))]
struct BrickWall : Wall {
    function config(var p : building_static_params) {
        self.wall_config(p)
        p {
            laborers = 0
            fire_risk = 0
            damage_risk = 0
        }
    }
}

[building(type=mud_wall)]
struct MudWall : Wall {
    function config(var p : building_static_params) {
        self.wall_config(p)
    }
}

struct Tower : BuildingBase {
    function tower_config(var p : building_static_params) {
        p {
            building_size = 2
            fire_proof = true
            labor_category = LaborCategory.military

            meta { text_id = 91; help_link = "message_building_defensive_structures" }
            flags { is_wall = true }

            animations {
                Anim preview { pack = Pack.general; id = 135 }
                Anim base { pack = Pack.general; id = 135 }
            }
        }
    }

    function on_place_update_tiles(orientation, style : int) {
        b.place_tiles(b.params().first_image("base"), TERRAIN_BUILDING | TERRAIN_GATEHOUSE)
        update_area_walls(b.tile, settings.joined_walls_size)
    }

    function place_ballista() {
        var ballista = figure_create(FigureType.ballista, b.road_access, DIR_TOP_RIGHT)
        ballista.action_state = int16(int(BallistaAction.looking))
        ballista.set_home(*b)
        b.fill_slot(BuildingSlot.ballista, *ballista)
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.road_access_tile().valid) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        if (b.num_workers <= 0) {
            return
        }
        if (!b.has_figure(BuildingSlot.service)) {
            request_tower_sentry()
        } elif (!b.has_figure(BuildingSlot.ballista)) {
            self.place_ballista()
        }
    }
}

[building(type=brick_tower)]
struct BrickTower : Tower {
    function config(var p : building_static_params) {
        self.tower_config(p)
        p {
            cost = (50, 100, 150, 300, 500)
            laborers = 20
            fire_risk = 0
            damage_risk = 4
            min_houses_coverage = 50

            desirability { value = 16; step = 2; step_size = -3; radius = 5 }
        }
    }
}

[building(type=tower)]
struct StrongTower : Tower {
    function config(var p : building_static_params) {
        self.tower_config(p)
        p {
            cost = (50, 80, 100, 150, 300)
            laborers = 20
            fire_risk = 4
            damage_risk = 4
            min_houses_coverage = 50

            flags { is_defense = true }
            desirability { value = -6; step = 1; step_size = 1; radius = 6 }
        }
    }
}

[building(type=mud_tower)]
struct MudTower : Tower {
    function config(var p : building_static_params) {
        self.tower_config(p)
        p {
            cost = (30, 120, 150, 180, 225)
            laborers = 6
            fire_risk = 0
            damage_risk = (3, 12, 15, 18, 22)
            min_houses_coverage = 51

            flags { is_defense = true }
            desirability { value = -8; step = 1; step_size = 2; radius = 3 }
        }
    }
}
