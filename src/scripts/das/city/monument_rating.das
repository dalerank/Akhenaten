module monument_rating

require engine_natives
require game/script_events

let MONUMENT_GOALS = 3
let FINISHED_STAGE = -1
let RATING_FACTOR = 6.32lf
let MAX_PARTS = 256
let MATERIAL_LOADS_PER_POINT = 32
let GOODS_LOADS_PER_POINT = 16

struct MonumentGoal {
    id : int
    building : BuildingType
    weight : int
}

let MONUMENTS = fixed_array(
    MonumentGoal(id = 1, building = BuildingType.small_bent_pyramid, weight = 4),
    MonumentGoal(id = 2, building = BuildingType.medium_bent_pyramid, weight = 10),
    MonumentGoal(id = 3, building = BuildingType.small_mudbrick_pyramid, weight = 4),
    MonumentGoal(id = 4, building = BuildingType.medium_mudbrick_pyramid, weight = 12),
    MonumentGoal(id = 5, building = BuildingType.large_mudbrick_pyramid, weight = 26),
    MonumentGoal(id = 6, building = BuildingType.mudbrick_pyramid_complex, weight = 48),
    MonumentGoal(id = 7, building = BuildingType.grand_mudbrick_pyramid_complex, weight = 80),
    MonumentGoal(id = 8, building = BuildingType.small_stepped_pyramid, weight = 3),
    MonumentGoal(id = 9, building = BuildingType.medium_stepped_pyramid, weight = 9),
    MonumentGoal(id = 10, building = BuildingType.large_stepped_pyramid, weight = 20),
    MonumentGoal(id = 11, building = BuildingType.stepped_pyramid_complex, weight = 36),
    MonumentGoal(id = 12, building = BuildingType.grand_stepped_pyramid_complex, weight = 60),
    MonumentGoal(id = 13, building = BuildingType.small_pyramid, weight = 4),
    MonumentGoal(id = 14, building = BuildingType.medium_pyramid, weight = 12),
    MonumentGoal(id = 15, building = BuildingType.large_pyramid, weight = 26),
    MonumentGoal(id = 16, building = BuildingType.pyramid_complex, weight = 48),
    MonumentGoal(id = 17, building = BuildingType.grand_pyramid_complex, weight = 80),
    MonumentGoal(id = 18, building = BuildingType.small_mastaba, weight = 2),
    MonumentGoal(id = 19, building = BuildingType.medium_mastaba, weight = 3),
    MonumentGoal(id = 20, building = BuildingType.large_mastaba, weight = 11),
    MonumentGoal(id = 21, building = BuildingType.sphinx, weight = 10),
    MonumentGoal(id = 22, building = BuildingType.small_obelisk, weight = 1),
    MonumentGoal(id = 23, building = BuildingType.large_obelisk, weight = 3),
    MonumentGoal(id = 24, building = BuildingType.sun_temple, weight = 4),
    MonumentGoal(id = 25, building = BuildingType.mausoleum, weight = 5),
    MonumentGoal(id = 26, building = BuildingType.mausoleum, weight = 5),
    MonumentGoal(id = 27, building = BuildingType.mausoleum, weight = 5),
    MonumentGoal(id = 28, building = BuildingType.pharos_lighthouse, weight = 8),
    MonumentGoal(id = 29, building = BuildingType.alexandria_library, weight = 12),
    MonumentGoal(id = 30, building = BuildingType.caesareum, weight = 10),
    MonumentGoal(id = 31, building = BuildingType.colossi, weight = 5),
    MonumentGoal(id = 32, building = BuildingType.temple_of_luxor, weight = 5),
    MonumentGoal(id = 33, building = BuildingType.small_royal_tomb, weight = 4),
    MonumentGoal(id = 34, building = BuildingType.medium_royal_tomb, weight = 12),
    MonumentGoal(id = 35, building = BuildingType.large_royal_tomb, weight = 26),
    MonumentGoal(id = 36, building = BuildingType.grand_royal_tomb, weight = 48),
    MonumentGoal(id = 37, building = BuildingType.abu_simbel, weight = 48)
)

let BURIAL_MATERIALS = fixed_array(Resource.grain, Resource.gamemeat, Resource.gems, Resource.timber, Resource.stone,
    Resource.limestone, Resource.granite, Resource.sandstone)
let BURIAL_GOODS = fixed_array(Resource.weapons, Resource.pottery, Resource.beer, Resource.linen,
    Resource.luxury_goods, Resource.papyrus, Resource.chariots)

[script_call]
function monument_goal_id(building : BuildingType) : int {
    for (monument in MONUMENTS) {
        if (monument.building == building) {
            return monument.id
        }
    }
    return 0
}

function weight_of(goal : int) : int {
    return goal > 0 && goal <= length(MONUMENTS) ? MONUMENTS[goal - 1].weight : 0
}

[script_call]
function monument_weight(building : BuildingType) : int {
    return weight_of(monument_goal_id(building))
}

function fits_goal(building : BuildingType; goal : int) : bool {
    return goal > 0 && goal <= length(MONUMENTS) && MONUMENTS[goal - 1].building == building
}

function has_goals() : bool {
    return monument_goal(0) != 0 || monument_goal(1) != 0 || monument_goal(2) != 0
}

[script_call]
function monument_type(id : int) : BuildingType {
    var part = id
    for (_ in 0..MAX_PARTS) {
        let b & = unsafe(get_building(part))
        if (monument_goal_id(b.building_type) != 0) {
            return b.building_type
        }
        part = int(b.next_part_building_id)
        if (part == 0) {
            break
        }
    }
    return get_building(id).building_type
}

function goal_buildings() : int[3] {
    var slots : int[3]
    for (i in 0..city_monuments_list_refresh()) {
        let id = city_monuments_list_id_at(i)
        if (id == 0 || monument_carried_over(get_building(id))) {
            continue
        }
        let building = monument_type(id)
        for (slot in 0..MONUMENT_GOALS) {
            if (slots[slot] == 0 && fits_goal(building, monument_goal(slot))) {
                slots[slot] = id
                break
            }
        }
    }
    return slots
}

[script_call]
function monument_goal_building(slot : int) : int {
    return goal_buildings()[slot]
}

[script_call]
function monument_goal_free(building : BuildingType) : bool {
    if (monument_goal_id(building) == 0 || !has_goals()) {
        return true
    }
    let slots = goal_buildings()
    for (id, slot in slots, 0..MONUMENT_GOALS) {
        if (id == 0 && fits_goal(building, monument_goal(slot))) {
            return true
        }
    }
    return false
}

function progress(b : Building) : int {
    let stage = b.monument_stage
    if (stage == FINISHED_STAGE) {
        return 100
    }
    let stages = b.monument_stages
    return stages > 0 ? clamp(((stage - 1) * 100 + b.monument_material_pct) / stages, 0, 100) : 0
}

function burial_points() : int {
    var points = 0
    for (good in BURIAL_MATERIALS) {
        points += loads_sent(good) / MATERIAL_LOADS_PER_POINT
    }
    for (good in BURIAL_GOODS) {
        points += loads_sent(good) / GOODS_LOADS_PER_POINT
    }
    return points
}

function loads_sent(good : Resource) : int {
    return (scenario_burial_provisions_required(int(good)) != 0
        ? scenario_burial_provisions_dispatched(int(good)) : 0)
}

[script_call]
function monument_rating_of(points : int; unfinished : bool) : int {
    let rating = sqrt(double(points)) * RATING_FACTOR + 0.5lf
    return clamp(int(unfinished ? max(rating - 1.0lf, 0.0lf) : rating), 0, 100)
}

[script_call]
function monument_rating() : int {
    if (!has_goals()) {
        return 0
    }
    var points = burial_points()
    var unfinished = false
    let slots = goal_buildings()
    for (id, slot in slots, 0..MONUMENT_GOALS) {
        if (id == 0 || !get_building(id).has_monument) {
            continue
        }
        let done = progress(get_building(id))
        unfinished ||= done < 100
        points += weight_of(monument_goal(slot)) * done / 100
    }
    return monument_rating_of(points, unfinished)
}

[on_event]
function on_month(ev : event_advance_month) {
    city_ratings_set_monument(monument_rating())
}

function finished_goals() : int[3] {
    var slots = goal_buildings()
    for (id in slots) {
        if (id != 0 && (!get_building(id).has_monument || progress(get_building(id)) < 100)) {
            id = 0
        }
    }
    return slots
}

[script_call]
function finished_monuments_count() : int {
    var count = 0
    for (id in finished_goals()) {
        count += id != 0 ? 1 : 0
    }
    return count
}

[script_call]
function finished_monuments_weight() : int {
    var weight = 0
    for (id, slot in finished_goals(), 0..MONUMENT_GOALS) {
        weight += id != 0 ? weight_of(monument_goal(slot)) : 0
    }
    return weight
}
