function copper_can_place(cx, cy, feature) {
    game_features.set('gameplay_copper_mine_can_build_near_mountains', feature)
    if (!test_planner_enter_build_mode(BUILDING_COPPER_MINE)) {
        return -1
    }
    city_planner.update(cx, cy)
    var result = city_planner.can_be_placed() == CAN_PLACE ? 1 : 0
    test_planner_exit_build_mode()
    return result
}

function run_test() {
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)

    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0

    terrain.add({ x: cx + 2, y: cy }, TERRAIN_ROCK | TERRAIN_ORE)
    terrain.add({ x: cx + 2, y: cy + 1 }, TERRAIN_ROCK | TERRAIN_ORE)
    var og_ore = copper_can_place(cx, cy, false)

    terrain.remove({ x: cx + 2, y: cy }, TERRAIN_ORE)
    terrain.remove({ x: cx + 2, y: cy + 1 }, TERRAIN_ORE)
    var og = copper_can_place(cx, cy, false)
    var enhanced = copper_can_place(cx, cy, true)
    __log_info_native('[test:copper_near_mountains] ore: og=' + og_ore + ' plain rock: og=' + og + ' enhanced=' + enhanced)
    if (og_ore == 1 && og == 0) {
        __log_marker('copper_near_mountains_og_needs_ore_ok')
    }
    if (enhanced == 1) {
        __log_marker('copper_near_mountains_plain_rock_ok')
    }
    __test_signal_ready()
}

function check_valid() {
    return __test_find_inlog('[test-marker] copper_near_mountains_og_needs_ore_ok')
        && __test_find_inlog('[test-marker] copper_near_mountains_plain_rock_ok')
}
