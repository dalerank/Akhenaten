module fortifications

require building_base
require building_config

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
