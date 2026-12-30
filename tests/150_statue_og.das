require tests/industry

let STATUE = BuildingType.small_statue
let LOOKS = 4
let TURNS = 16

function turn_counter() : int {
    return city_planner_global_rotation() * LOOKS + city_planner_building_variant()
}

[export]
function run_test() {
    for (feature in fixed_array("gameplay_change_statue_variants", "gameplay_change_guild_statue_service")) {
        check(!game_feature_default_bool(feature), "{feature} is off by default")
        set_feature(feature, false)
    }
    check_by_difficulty(STATUE, "cost", fixed_array(3, 10, 12, 14, 18))
    check_by_difficulty(BuildingType.medium_statue, "cost", fixed_array(12, 48, 60, 72, 90))

    start_city(100000)
    let tile = test_find_buildable_tile(STATUE)
    check(test_planner_enter_build_mode(STATUE), "the build mode of the statue")
    city_planner_update(tile.x, tile.y)
    check_equal(turn_counter(), 0, "the first look")
    for (turn in range(1, TURNS + 2)) {
        emit(event_rotate_building(value = 1))
        test_process_events()
        check_equal(turn_counter(), turn % TURNS, "the look after {turn} turns")
    }

    check(planner_accepts(tile), "a statue on clear land")
    map_terrain_add(tile, TERRAIN_FLOODPLAIN)
    check(!planner_accepts(tile), "no statue on the floodplain")
    map_terrain_remove(tile, TERRAIN_FLOODPLAIN)
    check(!planner_accepts(int2(1)), "no statue at the edge of the map")
    test_planner_exit_build_mode()
}
