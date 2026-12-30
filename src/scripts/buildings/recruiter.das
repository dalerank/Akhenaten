module recruiter

require building_base
require building_config
require building_data
require recruiter_orders
require ../figures/batalions.das
require ../figures/walker_actions.das

struct Config {
    equipment : int = 100
    academy_experience : int = 25
    seth_experience : int = 10
    max_experience : int = 100
    farthest : int = 10000
}

let settings = Config()
let academies = fixed_array(BuildingType.military_academy, BuildingType.military_academy_2, BuildingType.military_academy_3)
let towers = fixed_array(BuildingType.mud_tower, BuildingType.brick_tower, BuildingType.tower)

function divide_round_up(value, divisor : int) : int {
    return (value + divisor - 1) / divisor
}

function train_recruit(var m : Formation; has_academy : bool) {
    let has_seth = temple_complex_id(BuildingType.temple_complex_seth) != 0
    let training = (has_academy ? settings.academy_experience : 0) + (has_seth ? settings.seth_experience : 0)
    let experience = int(m.experience)
    let others = max(0, int(m.num_figures) - 1)
    if (experience < settings.academy_experience && training == settings.academy_experience) {
        m.experience = uint16(divide_round_up(others * experience + settings.academy_experience, others + 1))
        return
    }
    let total = (others * 2 + 1) * experience + training
    m.experience = uint16(min(divide_round_up(total, others * 2 + 2), settings.max_experience))
}

function closest_academy(fort : Building) : int {
    var found = 0
    var closest = settings.farthest
    for (kind in academies) {
        each_building(kind, $(var b : Building) {
            let distance = fort.tile.distance_to(b.tile)
            let id = int(b.id)
            if (b.state == BuildingState.valid && b.num_workers >= int(b.max_workers)
                && (distance < closest || (distance == closest && id < found))) {
                closest = distance
                found = id
            }
        })
    }
    return found
}

[script_call]
function batalion_for_recruit(recruiter_id : int) : int {
    var b = building_at(recruiter_id)
    return b != null ? (*b).batalion_in_need() : -1
}

[script_call]
function recruit_soldier(recruiter_id : int) : bool {
    var b = building_at(recruiter_id)
    return b != null && (*b).recruit_soldier()
}

[script_call]
function recruit_tower_sentry(recruiter_id : int) : bool {
    var b = building_at(recruiter_id)
    return b != null && (*b).recruit_tower_sentry()
}

function batalion_in_need(b : Building) : int {
    let has_weapons = b.stored_resource(Resource.weapons) > 0
    let has_chariots = b.stored_resource(Resource.chariots) > 0
    let nearest_only = game_feature("gameplay_change_recruit_nearest_fort")
    var found = 0
    var best_rank = 0
    var closest = settings.farthest
    each_batalion($(m : Formation) {
        let wanted = m.recruits
        if (int(m.in_distant_battle) != 0 || int(m.ship_figure_id) != 0 || wanted == Recruits.none
            || (wanted == Recruits.infantry && !has_weapons) || (wanted == Recruits.charioteers && !has_chariots)) {
            return
        }
        let rank = nearest_only ? 0 : int(wanted)
        let distance = b.tile.distance_to(get_building(int(m.building_id)).tile)
        if (rank > best_rank || (rank == best_rank && distance < closest)) {
            found = int(m.id)
            best_rank = rank
            closest = distance
        }
    })
    return found
}

function take_equipment(var b : Building; wanted : Recruits) {
    if (wanted == Recruits.infantry || wanted == Recruits.charioteers) {
        let equipment = wanted == Recruits.charioteers ? Resource.chariots : Resource.weapons
        b.consume_resource(equipment, min(settings.equipment, b.stored_resource(equipment)))
    }
}

function recruit_soldier(var b : Building) : bool {
    let id = b.batalion_in_need()
    if (id == 0) {
        return false
    }
    var m & = unsafe(get_formation(id))
    b.take_equipment(m.recruits)
    var f = figure_create(m.figure_type, b.road_access, DIR_TOP_RIGHT)
    f.formation_id = int16(id)
    f.formation_at_rest = uint8(1)

    let academy_id = closest_academy(get_building(int(m.building_id)))
    let road = academy_id != 0 ? get_building(academy_id).road_access_tile() : Tile()
    if (road.valid) {
        f.advance_action(int(SoldierAction.going_to_military_academy))
        f.set_destination(road)
    } else {
        f.advance_action(int(SoldierAction.going_to_fort))
    }

    count_formation_figures()
    m.train_recruit(academy_id != 0)
    return true
}

function tower_in_need(b : Building) : int {
    let any_network = game_feature("gameplay_change_tower_sentries_go_offroad")
    var found = 0
    for (kind in towers) {
        each_building(kind, $(var tower : Building) {
            if ((found == 0 || int(tower.id) < found) && tower.state == BuildingState.valid
                && tower.num_workers > 0 && !tower.has_figure(BuildingSlot.service)
                && (any_network || int(tower.road_network_id) == int(b.road_network_id))) {
                found = int(tower.id)
            }
        })
    }
    return found
}

function recruit_tower_sentry(var b : Building) : bool {
    let tower_id = has_tower_sentry_request() ? b.tower_in_need() : 0
    if (tower_id == 0) {
        return false
    }
    var tower & = unsafe(get_building(tower_id))
    var f = figure_create(FigureType.tower_sentry, b.road_access, DIR_TOP_RIGHT)
    f.action_state = int16(int(TowerSentryAction.going_to_tower))
    let road = tower.road_access_tile().valid ? tower.road_access_tile() : tower.road_access
    if (road.valid) {
        f.set_destination(road)
    } else {
        f.poof()
    }
    tower.fill_slot(BuildingSlot.service, *f)
    f.set_home(tower)
    return true
}

[building(type=recruiter)]
struct Recruiter : BuildingBase {
    d : RecruiterData?

    function saved_bytes() : int {
        return typeinfo sizeof(type<RecruiterData>)
    }

    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (30, 50, 100, 200, 300)
            laborers = 10
            fire_risk = 4
            damage_risk = 1
            labor_category = LaborCategory.military
            min_houses_coverage = 100
            info_sound = "Wavs/BARRACK.WAV"

            meta { text_id = 136; help_link = "message_building_recruiter_academy" }
            flags { is_military = true }
            desirability { value = -6; step = 1; step_size = 1; radius = 3 }
            planner_update_rule { unique_building = true; unique_unless = "gameplay_change_multiple_barracks" }

            animations {
                Anim preview { pack = Pack.general; id = 166 }
                Anim base { pack = Pack.general; id = 166 }
                Anim work { pos = (10, 10); pack = Pack.general; id = 166; offset = 1; max_frames = 11 }
            }
        }
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.has_road_access) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        let delay = b.figure_spawn_timer()
        b.figure_spawn_delay += 1
        if (b.figure_spawn_delay <= delay) {
            return
        }
        b.figure_spawn_delay = 0
        if (int(d.priority) == int(Priority.forts)) {
            if (!(*b).recruit_soldier()) {
                (*b).recruit_tower_sentry()
            }
        } elif (!(*b).recruit_tower_sentry()) {
            (*b).recruit_soldier()
        }
    }

    function add_resource(resource : int; amount : int) {
        if (resource == int(Resource.weapons)) {
            b.store_resource(Resource.weapons, amount)
        } elif (resource == int(Resource.chariots)) {
            b.store_resource(Resource.chariots, amount)
        }
    }
}
