module ferry_routes

let LANDING_SIZE = 2

struct FerryRouteConfig {
    remake_reach : int = 4
    remake_farthest : int = 9999
}

let ferry_route_settings = FerryRouteConfig()

let FORWARD = fixed_array(int2(0, -1), int2(1, 0), int2(0, 1), int2(-1, 0))
let SIDEWAYS = fixed_array(int2(1, 0), int2(0, 1), int2(1, 0), int2(0, 1))

function follows_remake() : bool {
    return game_feature.gameplay_change_ferry_remake
}

function opposite(orientation : int) : int {
    return (orientation + 2) % 4
}

function each_landing(blk : block<(var b : Building) : void>) {
    var id = next_ferry_landing(0)
    while (id != 0) {
        invoke(blk, unsafe(get_building(id)))
        id = next_ferry_landing(id)
    }
}

function landing_at(site : Tile) : Building? {
    var b = building_at(site.building_id())
    return (b != null && b.building_type == BuildingType.ferry && b.tile == site) ? b : null
}

function in_fan(from : Tile; orientation : int; to : Tile; route_length : int) : bool {
    let offset = to - from
    let forward = offset * FORWARD[orientation]
    let sideways = offset * SIDEWAYS[orientation]
    let along = forward.x + forward.y
    return (along >= 0 && along <= route_length * 2
        && abs(sideways.x + sideways.y) <= min(along, ferry_route_half_width()))
}

function route_length(site : Tile; orientation : int) : int {
    let longest = ferry_route_max_length()
    var tile = site
    for (water in range(longest)) {
        tile = tile.neighbour(orientation * 2)
        let ahead = tile.neighbour(orientation * 2)
        if ((ahead.raw_terrain & TERRAIN_TREE) != 0 || ahead.sprite_animation != 0) {
            return water + 2
        }
        if ((ahead.raw_terrain & TERRAIN_WATER) == 0) {
            return longest
        }
    }
    return longest + 1
}

function start_water_route(site : Tile) : bool {
    let water = site.water_beside(LANDING_SIZE)
    if (!water.valid) {
        return false
    }
    measure_water_from(water)
    return true
}

function water_route_reaches(site : Tile) : bool {
    let water = site.water_beside(LANDING_SIZE)
    return water.valid && water_path_to(water)
}

function route_to_first(site : Tile; orientation : int; first : Building) : bool {
    let length = route_length(first.tile, first.orientation)
    return (orientation == opposite(first.orientation) && in_fan(site, orientation, first.tile, length)
        && start_water_route(site) && water_route_reaches(first.tile))
}

function has_far_bank(site : Tile; orientation : int) : bool {
    let length = route_length(site, orientation)
    let facing = opposite(orientation)
    if (!start_water_route(site)) {
        return false
    }
    for (along in range(length * 2 + 1)) {
        let half_width = min(along, ferry_route_half_width())
        for (side in range(-half_width, half_width + 1)) {
            let candidate = site + FORWARD[orientation] * along + SIDEWAYS[orientation] * side
            if (!candidate.inside()) {
                continue
            }
            let landing = landing_at(candidate)
            if (landing != null && landing.linked_ferry == FERRY_LINK_NONE) {
                return true
            }
            if (candidate.shore_facing(LANDING_SIZE) == facing && in_fan(candidate, facing, site, length)
                && water_route_reaches(candidate)) {
                return true
            }
        }
    }
    return false
}

function link_landings(var a : Building; var b : Building) {
    a.linked_ferry = int(b.id)
    b.linked_ferry = int(a.id)
}

function link_new_landings() {
    var fresh : array<int>
    each_landing($(var b : Building) {
        if (b.valid && b.linked_ferry == FERRY_LINK_UNKNOWN) {
            fresh.push(int(b.id))
        }
    })
    for (i in range(length(fresh))) {
        var first & = unsafe(get_building(fresh[i]))
        for (j in range(i + 1, length(fresh))) {
            var second & = unsafe(get_building(fresh[j]))
            if (first.linked_ferry == FERRY_LINK_UNKNOWN && second.linked_ferry == FERRY_LINK_UNKNOWN
                && route_to_first(second.tile, second.orientation, first)) {
                link_landings(first, second)
            }
        }
        if (first.linked_ferry == FERRY_LINK_UNKNOWN) {
            first.linked_ferry = FERRY_LINK_NONE
        }
    }
}

function mark_linked_lanes() {
    each_landing($(var b : Building) {
        let partner = b.valid ? b.ferry_partner() : null
        if (partner != null) {
            let from = b.tile.water_beside(b.size)
            let to = partner.tile.water_beside(partner.size)
            if (from.valid && to.valid) {
                mark_ferry_lane(from, to)
            }
        }
    })
}

function too_far_for_remake(a, b : Tile) : bool {
    let gap = abs(a - b)
    return gap.x > ferry_route_settings.remake_reach && gap.y > ferry_route_settings.remake_reach
}

function mark_remake_lanes() {
    each_landing($(var a : Building) {
        var id = next_ferry_landing(int(a.id))
        while (id != 0) {
            let b & = unsafe(get_building(id))
            if (!too_far_for_remake(a.tile, b.tile)) {
                for (from in range(2)) {
                    for (to in range(2)) {
                        mark_ferry_lane(a.shore_tile(a.orientation, from), b.shore_tile(b.orientation, to))
                    }
                }
            }
            id = next_ferry_landing(id)
        }
    })
}

function water_joins(from, to : Building) : bool {
    for (start in range(2)) {
        let begin = from.shore_tile(from.orientation, start)
        if (!begin.valid) {
            continue
        }
        measure_water_from(begin)
        for (finish in range(2)) {
            let end = to.shore_tile(to.orientation, finish)
            if (end.valid && water_path_to(end)) {
                return true
            }
        }
    }
    return false
}

[script_call]
function nearest_ferry_landing(id : int) : int {
    let home & = unsafe(get_building(id))
    var nearest = 0
    var closest = ferry_route_settings.remake_farthest
    each_landing($(var other : Building) {
        if (int(other.id) == id || too_far_for_remake(home.tile, other.tile) || !water_joins(other, home)) {
            return
        }
        let gap = home.tile - other.tile
        let distance = gap.x * gap.x + gap.y * gap.y
        if (distance < closest) {
            closest = distance
            nearest = int(other.id)
        }
    })
    return nearest
}

[script_call]
function update_ferry_routes() {
    clear_ferry_lanes()
    if (follows_remake()) {
        mark_remake_lanes()
    } else {
        link_new_landings()
        mark_linked_lanes()
    }
    update_citizen_routing()
}
