module governors shared public

require tests/integral_test public
require math

let GOVERNOR_DAY_TICKS = 50
let GOVERNOR_YEAR = 192
let STARTER_LOTS = 20
let STARTER_RADIUS = 25

function beside_road(tile : int2) : bool {
    for (side in fixed_array(int2(1, 0), int2(-1, 0), int2(0, 1), int2(0, -1))) {
        if (map_terrain_is(tile + side, TERRAIN_ROAD)) {
            return true
        }
    }
    return false
}

function settle_along_road(center : int2) : int {
    var lots = 0
    for (ring in range(STARTER_RADIUS)) {
        for (dy in range(-ring, ring + 1)) {
            for (dx in range(-ring, ring + 1)) {
                let tile = center + int2(dx, dy)
                if (lots >= STARTER_LOTS || max(abs(dx), abs(dy)) != ring
                    || !map_terrain_is(tile, TERRAIN_GROUNDWATER) || !beside_road(tile)) {
                    continue
                }
                test_building_place(BuildingType.house_crude_hut, tile)
                if (map_terrain_is(tile, TERRAIN_BUILDING)) {
                    ++lots
                }
            }
        }
    }
    return lots
}

function start_governor(mission : int; center : int2) {
    test_features_default()
    test_crt_srand(1)
    game_load_mission(mission, 1)
    test_random_set_state(1, 1)
    test_process_events()
    check_equal(settle_along_road(center), STARTER_LOTS, "the first house lots of the mission {mission}")
    set_governor_option("active", 1)
}

function buildings_of(kind : BuildingType) : array<int> {
    return <- [for (id in range(1, MAX_BUILDINGS)); id; where building_type(id) == int(kind)]
}

function govern(days : int) {
    for (_ in range(days)) {
        test_run_ticks(GOVERNOR_DAY_TICKS)
    }
}

function govern_until(days : int; ready : block<() : bool>) : bool {
    for (_ in range(days)) {
        if (invoke(ready)) {
            return true
        }
        test_run_ticks(GOVERNOR_DAY_TICKS)
    }
    return invoke(ready)
}
