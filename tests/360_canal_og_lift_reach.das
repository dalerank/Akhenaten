require tests/land
require game/buildings/water_lift

let CANAL_LENGTH = 45

function step_away(tile, corner : int2) : int2 {
    return int2(tile.x < corner.x ? -1 : tile.x > corner.x + 1 ? 1 : 0,
        tile.y < corner.y ? -1 : tile.y > corner.y + 1 ? 1 : 0)
}

function check_canal(canal : array<int2>; wet : bool; what : string) {
    buildings_update_water_lifts_cycle()
    check_equal(count_wet(canal), wet ? length(canal) : 0, "wet tiles of the canal {what}")
    check_equal(map_terrain_is(canal[length(canal) - 1], TERRAIN_IRRIGATION_RANGE), wet, "irrigation at the end {what}")
}

[export]
function run_test() {
    start_city()
    let lift = place_water_lift()
    buildings_update_water_lifts_cycle()
    let output_tile = building_at(lift).output_tile(0)
    let output = int2(output_tile.x, output_tile.y)
    let step = step_away(output, building_tile(lift))
    check_not_equal(step, int2(0), "the way of the water out of the lift")
    var canal : array<int2>
    for (i in range(CANAL_LENGTH)) {
        canal.push(output + step * i)
        map_terrain_remove(canal[i], TERRAIN_WATER | TERRAIN_TREE | TERRAIN_ROCK | TERRAIN_FLOODPLAIN)
        map_terrain_add(canal[i], TERRAIN_CANAL)
    }
    check_canal(canal, true, "of a lift with workers")
    test_building_set_workers(lift, 0)
    check_canal(canal, false, "of a lift without workers")
    check_not_equal(int(building_at(lift).has_water_access), 1, "the water of a lift without workers")
}
