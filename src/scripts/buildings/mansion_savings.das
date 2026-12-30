module mansion_savings

require building_data

let MAX_SHOWN_SAVINGS = 32767
let GUARD_RADIUS = 2

struct MansionData {
    personal_savings : int
}

struct MansionShare {
    building : BuildingType
    share : int
}

let MANSIONS = fixed_array(
    MansionShare(building = BuildingType.personal_mansion, share = 1),
    MansionShare(building = BuildingType.family_mansion, share = 2),
    MansionShare(building = BuildingType.dynasty_mansion, share = 3)
)

function is_mansion(b : Building) : bool {
    for (mansion in MANSIONS) {
        if (mansion.building == b.building_type) {
            return true
        }
    }
    return false
}

function lose_savings(amount : int) {
    kingdom().personal_savings = max(0, kingdom().personal_savings - amount)
}

[script_call]
function share_mansion_savings() {
    var shares = 0
    for (mansion in MANSIONS) {
        each_building(mansion.building, $(var _b : Building) {
            shares += mansion.share
        })
    }
    let savings = kingdom().personal_savings
    for (mansion in MANSIONS) {
        var value = 0
        if (savings > 0 && shares > 0) {
            value = int(double(mansion.share) / double(shares) * double(savings))
        }
        each_building(mansion.building, $(var b : Building) {
            b.tax_income_or_storage = int16(min(value, MAX_SHOWN_SAVINGS))
            b.data(type<MansionData>).personal_savings = value
        })
    }
}

function constable_on_tile(tile : Tile) : bool {
    var id = tile.figure_id()
    while (id > 0) {
        let f = figure_view(id)
        if (f.figure_type == FigureType.constable && f.alive) {
            return true
        }
        if (f.next_on_tile == id) {
            break
        }
        id = f.next_on_tile
    }
    return false
}

function is_guarded(b : Building) : bool {
    for (y in range(-GUARD_RADIUS, b.size + GUARD_RADIUS)) {
        for (x in range(-GUARD_RADIUS, b.size + GUARD_RADIUS)) {
            if (constable_on_tile(b.tile + int2(x, y))) {
                return true
            }
        }
    }
    return false
}
