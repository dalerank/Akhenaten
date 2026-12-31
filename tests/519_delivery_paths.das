require tests/integral_test

let KEPT = 4
let SHOWN = "gameui_show_delivery_paths"

function add_path(id : int; tile : int2) : int {
    let path = test_recorded_path_acquire()
    check(path != 0, "a new path")
    test_recorded_path_append(path, tile.x, tile.y)
    test_building_push_recorded_path(id, path)
    return path
}

function kept_paths(id : int) : array<int> {
    return <- [for (index in range(KEPT)); test_building_recorded_path_at(id, index)]
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(500000)
    let center = map_center()
    let granary = create_building(BuildingType.granary, center)
    var paths : array<int>
    for (x in range(KEPT)) {
        paths.push(add_path(granary, center + int2(x, 0)), 0)
        check_equal(test_building_recorded_path_at(granary, 0), paths[0], "the newest path")
    }
    check(test_recorded_path_tile_count(paths[0]) >= 1, "the tiles of a path")
    check_equal("{kept_paths(granary)}", "{paths}", "the paths of the granary")

    let oldest = paths[KEPT - 1]
    paths.pop()
    paths.push(add_path(granary, center + int2(KEPT, 0)), 0)
    check_equal("{kept_paths(granary)}", "{paths}", "the paths of the granary after a fifth one")
    check_equal(test_recorded_path_used(oldest), 0, "the oldest path is in use")

    for (kind, x in fixed_array(BuildingType.hunting_lodge, BuildingType.village_palace, BuildingType.bazaar),
        fixed_array(8, 14, 18)) {
        let id = create_building(kind, center + int2(x, 0))
        let path = add_path(id, center + int2(x, 0))
        check_equal(test_building_recorded_path_at(id, 0), path, "the path of {kind}")
        check_equal("{kept_paths(granary)}", "{paths}", "the paths of the granary with those of {kind}")
    }

    check(!game_feature_default_bool(SHOWN), "the paths are not shown by default")
    for (shown in fixed_array(true, false)) {
        set_feature(SHOWN, shown)
        check_equal(feature_enabled(SHOWN), shown, "the paths are shown")
    }
}
