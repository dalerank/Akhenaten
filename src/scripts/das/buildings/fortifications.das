module fortifications

require building_base
require building_config

struct Wall : BuildingBase {
    function wall_config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 138, offset = 27)
            animations.base = Anim(pack = Pack.general, id = 138)
            building_size = 1
            planner_update_rule.is_draggable = true
            cost.set(7, 12, 25, 40, 70)
            desirability.value.set(-3)
            desirability.step.set(3)
            desirability.step_size.set(3)
            desirability.radius.set(3)
            flags.is_wall = true
            flags.is_defense = true
        }
    }
}

[building(types=(brick_wall, wall))]
struct BrickWall : Wall {
    function config(var p : building_static_params) {
        self.wall_config(p)
        with (p) {
            laborers.set(0)
            fire_risk.set(0)
            damage_risk.set(0)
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
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 135)
            animations.base = Anim(pack = Pack.general, id = 135)
            building_size = 2
            fire_proof = true
            labor_category = LaborCategory.military
            meta.text_id = 91
            meta.help_link = "message_building_defensive_structures"
            flags.is_wall = true
        }
    }
}

[building(type=brick_tower)]
struct BrickTower : Tower {
    function config(var p : building_static_params) {
        self.tower_config(p)
        with (p) {
            min_houses_coverage = 50
            cost.set(50, 100, 150, 300, 500)
            desirability.value.set(16)
            desirability.step.set(2)
            desirability.step_size.set(-3)
            desirability.radius.set(5)
            laborers.set(20)
            fire_risk.set(0)
            damage_risk.set(4)
        }
    }
}

[building(type=tower)]
struct StrongTower : Tower {
    function config(var p : building_static_params) {
        self.tower_config(p)
        with (p) {
            min_houses_coverage = 50
            cost.set(50, 80, 100, 150, 300)
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(6)
            laborers.set(20)
            fire_risk.set(4)
            damage_risk.set(4)
            flags.is_defense = true
        }
    }
}

[building(type=mud_tower)]
struct MudTower : Tower {
    function config(var p : building_static_params) {
        self.tower_config(p)
        with (p) {
            min_houses_coverage = 51
            cost.set(30, 120, 150, 180, 225)
            desirability.value.set(-8)
            desirability.step.set(1)
            desirability.step_size.set(2)
            desirability.radius.set(3)
            laborers.set(6)
            fire_risk.set(0)
            damage_risk.set(3, 12, 15, 18, 22)
            flags.is_defense = true
        }
    }
}
