module beast_raids

require engine_natives
require predators

struct RaidRules {
    people_per_beast : int = 400
    fewest_beasts : int = 3
    most_beasts : int = 8
    shortest_months : int = 2
    random_months : int = 4
    days_in_month : int = 16
}

let raid_rules = RaidRules()

function can_walk(tile : Tile) : bool {
    return tile.valid && (tile.raw_terrain & TERRAIN_IMPASSABLE_OSTRICH) == 0
}

function start_beast_raid(beast : FigureType; temple, complex : BuildingType) : bool {
    var starts : array<Tile>
    each_building($(var b : Building) {
        if (b.building_type == temple || b.building_type == complex) {
            let road = b.road_access_tile()
            let start = road.can_walk() ? road : b.adjacent_land_tile()
            if (start.can_walk()) {
                starts.push(start)
            }
        }
    })
    if (empty(starts)) {
        return false
    }

    let beasts = clamp(population().current / raid_rules.people_per_beast, raid_rules.fewest_beasts, raid_rules.most_beasts)
    let months = raid_rules.shortest_months + random_byte() % raid_rules.random_months
    var raiders = 0
    for (i in range(beasts)) {
        var raider = figure_create(beast, starts[i % length(starts)], DIR_TOP_RIGHT)
        if (raider != null && int(raider.id) > 0) {
            start_curse_raid(*raider, months * raid_rules.days_in_month)
            raiders++
        }
    }
    return raiders > 0
}
