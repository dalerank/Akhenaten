module industry_management

let MANAGEMENT_RADIUS = 7
let UNMANAGED_INDUSTRY = fixed_array(
    BuildingType.storage_yard,
    BuildingType.storage_room,
    BuildingType.granary,
    BuildingType.food_mill,
    BuildingType.dock,
    BuildingType.dock_up
)

function is_manageable_industry(b : Building) : bool {
    if (b.building_type == BuildingType.none || (b.state != BuildingState.valid && b.state != BuildingState.mothballed)) {
        return false
    }
    if (!b.params().flags.is_industry || b.params().flags.is_farm || b.params().flags.is_guild) {
        return false
    }
    for (unmanaged in UNMANAGED_INDUSTRY) {
        if (b.building_type == unmanaged) {
            return false
        }
    }
    return true
}

function office_covers(office, b : Building) : bool {
    let left = office.tile.x - MANAGEMENT_RADIUS
    let top = office.tile.y - MANAGEMENT_RADIUS
    let side = office.size + 2 * MANAGEMENT_RADIUS
    let x = b.tile.x
    let y = b.tile.y
    return x + b.size > left && x < left + side && y + b.size > top && y < top + side
}

function managed_industry(office_id : int) : array<int> {
    var ids : array<int>
    let office & = get_building(office_id)
    if (office.building_type == BuildingType.industry_office) {
        for (id in range(1, MAX_BUILDINGS)) {
            let b & = get_building(id)
            if (is_manageable_industry(b) && office_covers(office, b)) {
                ids.push(id)
            }
        }
    }
    return <- ids
}

[script_call]
function managed_industry_count(office_id : int) : int {
    return length(managed_industry(office_id))
}

[script_call]
function managed_industry_id(office_id, index : int) : int {
    let ids <- managed_industry(office_id)
    return index < length(ids) ? ids[index] : 0
}

[script_call]
function industry_office_is_active(office_id : int) : bool {
    let office & = get_building(office_id)
    return (game_feature("gameplay_enhanced_industry_office")
        && office.building_type == BuildingType.industry_office
        && office.state == BuildingState.valid
        && office.num_workers > 0
        && office.stored_resource(Resource.papyrus) > 0)
}

[script_call]
function mothball_managed_industry(office_id : int; mothball : bool) : int {
    if (!industry_office_is_active(office_id)) {
        return 0
    }
    let from_state = mothball ? BuildingState.valid : BuildingState.mothballed
    let ids <- managed_industry(office_id)
    var changed = 0
    for (id in ids) {
        var b & = get_building(id)
        if (b.state == from_state) {
            b.mothball_toggle()
            changed++
        }
    }
    return changed
}
