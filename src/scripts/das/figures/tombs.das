module tombs

let mastabas = fixed_array(
    BuildingType.mausoleum, BuildingType.mausoleum_0, BuildingType.mausoleum_1, BuildingType.mausoleum_2,
    BuildingType.small_mastaba, BuildingType.medium_mastaba, BuildingType.large_mastaba
)

let royal_tombs = fixed_array(
    BuildingType.small_royal_tomb, BuildingType.medium_royal_tomb, BuildingType.large_royal_tomb,
    BuildingType.grand_royal_tomb, BuildingType.medium_royal_burial_tomb, BuildingType.large_royal_burial_tomb,
    BuildingType.grand_royal_burial_tomb
)

let pyramids = fixed_array(BuildingType.pyramid, BuildingType.pyramid_complex)

function as_resource(value : int) : Resource {
    return unsafe(reinterpret<Resource>(value))
}

function is_robbed_unfinished(b : Building) : bool {
    return has_value(mastabas, b.building_type) || has_value(royal_tombs, b.building_type)
}

function total_burial_loads() : int {
    var loads = 0
    for (resource in 0..RESOURCES_MAX) {
        loads += dispatched_burial_loads(as_resource(resource))
    }
    return loads
}

function tombs_have_provisions() : bool {
    fill_tombs_with_dispatched_loads()
    for (resource in 0..RESOURCES_MAX) {
        if (dispatched_burial_loads(as_resource(resource)) > 0) {
            return true
        }
    }
    return false
}

function tombs_attract_robbers() : bool {
    if (tombs_have_provisions()) {
        return true
    }
    var found = false
    each_building($(var b : Building) {
        if (!found && b.is_tomb && b.is_unfinished_monument && is_robbed_unfinished(b)) {
            found = true
        }
    })
    return found
}

function has_burial_loads(tomb : Building) : bool {
    for (resource in int(Resource.grain)..RESOURCES_MAX) {
        if (tomb.burial_stock(as_resource(resource)) > 0) {
            return true
        }
    }
    return false
}

function steal_first_load(var tomb : Building) : bool {
    fill_tombs_with_dispatched_loads()
    for (resource in int(Resource.grain)..RESOURCES_MAX) {
        if (tomb.burial_stock(as_resource(resource)) > 0 && tomb.take_burial_load(as_resource(resource))) {
            recount_dispatched_loads()
            return true
        }
    }
    return false
}

function steal_dearest_load(var tomb : Building) : bool {
    fill_tombs_with_dispatched_loads()
    var best = 0
    var best_price = 0
    for (resource in int(Resource.grain)..RESOURCES_MAX) {
        if (tomb.burial_stock(as_resource(resource)) > 0) {
            let price = buy_price(as_resource(resource))
            if (price > best_price) {
                best_price = price
                best = resource
            }
        }
    }
    if (best == 0 || !tomb.take_burial_load(as_resource(best))) {
        return false
    }
    recount_dispatched_loads()
    return true
}

function tomb_entrance(var tomb : Building) : Tile {
    let access = tomb.monument_access_point
    if (access.valid) {
        return access
    }
    let beside = tomb.access_tile()
    return beside.valid ? beside : tomb.tile
}
