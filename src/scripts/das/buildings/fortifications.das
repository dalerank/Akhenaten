module fortifications

require building_base
require building_config
require ../figures/walker_actions.das

struct Config {
    joined_walls_size : int = 5
}

let settings = Config()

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
