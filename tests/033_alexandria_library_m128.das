require tests/monuments

let LIBRARY = BuildingType.alexandria_library
let ALEXANDRIA = 128
let SAVE = "033_alexandria"

[export]
function run_test() {
    test_reload_city_session()
    scenario_building_allow(int(LIBRARY), false)
    test_set_campaign_scenario_id(ALEXANDRIA)
    check(test_save_memory(SAVE) && test_load_memory(SAVE), "the save and the load")
    test_drop_memory_save(SAVE)
    check(scenario_building_allowed(int(LIBRARY)), "the mission allows the library")

    let real_map = game_file_exists("Maps/Alexandria.map") && game_load_map("Alexandria.map", 1)
    if (!real_map) {
        test_reload_city_session()
    }
    test_set_treasury(RICH_CITY)
    test_monument_slots([LIBRARY])
    finish_library(place_monument(LIBRARY, real_map ? int2(132, 53) : int2(80), 25))
}
