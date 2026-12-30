require tests/integral_test

let PLAYER = "Apa"
let CURRENT = "Save/Apa/layout_current.svx"
let OLD = "Save/Apa/layout_old.svx"

function place_school() : int {
    let school = test_building_place(BuildingType.juggler_school)
    check(school != 0, "the school is placed")
    let tile = building_tile(school)
    for (x in range(3)) {
        map_terrain_add(tile + int2(x, 2), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_check_kingdome_access()
    test_building_set_workers(school, 5)
    set_building_property(school, "has_road_access", true)
    set_building_property(school, "figure_spawn_delay", 3)
    test_building_call(school, "spawn_figure")
    return school
}

function juggler_actions() : string {
    var actions = ""
    for (juggler in figures_of(FigureType.juggler)) {
        actions = "{actions} {figure_get_action_state(juggler)}"
    }
    return actions
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    game_feature_set("gameopt_player_name", PLAYER)
    place_school()
    let actions = juggler_actions()
    check_not_equal(actions, "", "the actions of the jugglers")

    check(game_write_savegame(CURRENT), "the city is saved")
    check(game_load_savegame(CURRENT), "the city is loaded")
    check_equal(juggler_actions(), actions, "the actions of the jugglers after the load")

    check(game_write_savegame(OLD), "the second save is written")
    check(test_legacyify_save(OLD) > 0, "the save gets an old version")
    check(!game_load_savegame(OLD), "the old save is refused")
    check_log("is older than 203")
    check(!game_file_exists("Save/Apa/layout_old_v189.svx"), "the old save leaves no copy")
    game_delete_savegame(CURRENT)
    game_delete_savegame(OLD)
}
