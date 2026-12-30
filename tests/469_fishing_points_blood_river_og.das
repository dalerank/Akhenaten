require tests/land
require tests/events

let DRIFT = "gameplay_change_fishing_points_drift"
let SWEEP_TICKS = 3 * 816
let POOL_CENTER = int2(12, 14)
let POOL_RADIUS = 8
let DRY_TILE = int2(12, 12)

function start_blood_river() {
    fire_event(ChainEvent(kind = EventType.blood_river, amount = 1))
}

function check_spots(spots : array<int>; on_grid : int; what : string) {
    check_equal("{figures_of(FigureType.fishing_point)}", "{spots}", "the fishing spots {what}")
    for (spot in spots) {
        check_equal(test_figure_on_map_grid(spot), on_grid, "the spot {spot} on the figure grid {what}")
    }
}

function check_spots_outlive_river() {
    let spots <- create_fishing_spots()
    check_equal(length(spots), 2, "fishing spots")
    check_spots(spots, 1, "before the blood river")
    start_blood_river()
    check_spots(spots, 0, "in the blood river")
    test_scenario_events_tick(SWEEP_TICKS)
    check_equal(test_blood_river_sweep_active(), 0, "the sweep of the blood river")
    check_spots(spots, 1, "after the blood river")
}

function create_pool_spot() : int {
    let spots <- create_fishing_spots()
    if (!check(!empty(spots), "a fishing spot in the pool")) {
        return 0
    }
    for (tile in tile_box(POOL_CENTER - int2(POOL_RADIUS), POOL_CENTER + int2(POOL_RADIUS))) {
        test_make_deep_water(tile.x, tile.y)
    }
    map_terrain_remove(DRY_TILE, TERRAIN_ALL)
    return spots[0]
}

function count_visited_tiles(spot, actions : int) : int {
    var visited : table<int2>
    for (action in range(actions)) {
        test_figure_action_perform(spot)
        let tile = figure_get_tile(spot)
        visited.insert(tile)
        let is_afloat = check(map_terrain_is(tile, TERRAIN_DEEPWATER), "deep water at {tile} after {action} actions")
        let is_seen = (test_blood_river_sweep_active() != 0
            || check_equal(test_figure_on_map_grid(spot), 1, "the spot on the figure grid after {action} actions"))
        if (!is_afloat || !is_seen) {
            break
        }
    }
    return length(visited)
}

[export]
function run_test() {
    set_feature(DRIFT, false)
    check_spots_outlive_river()
    check_equal(count_visited_tiles(create_pool_spot(), 600), 1, "tiles of a spot that stands still")

    set_feature(DRIFT, true)
    check(count_visited_tiles(create_pool_spot(), 600) >= 3, "a drifting spot moves")

    let spot = create_pool_spot()
    count_visited_tiles(spot, 37)
    let place = figure_get_tile(spot)
    start_blood_river()
    check_equal(count_visited_tiles(spot, 600), 1, "tiles of a drifting spot in the blood river")
    check_equal(figure_get_tile(spot), place, "the place of the spot in the blood river")
    check_equal(test_figure_on_map_grid(spot), 0, "the spot on the figure grid in the blood river")
    test_scenario_events_tick(SWEEP_TICKS)
    check(count_visited_tiles(spot, 600) >= 2, "the spot drifts again after the blood river")
    check_equal(test_blood_river_sweep_active(), 0, "the sweep of the blood river")
}
