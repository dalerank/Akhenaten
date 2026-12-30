require tests/integral_test

let PERWADJYT = 2
let NEKHEN = 3

function bridge_allowed() : bool {
    return scenario_building_allowed(int(BuildingType.low_bridge))
}

function load_bridges() : bool {
    return game_file_exists("Maps/Bridges.map") && game_load_map("Bridges.map", 1)
}

[export]
function run_test() {
    game_load_mission(PERWADJYT, 0)
    check(!bridge_allowed(), "no bridge on the first day of Perwadjyt")
    emit(event_use_building(kind = BuildingType.low_bridge, en = true))
    test_process_events()
    check(bridge_allowed(), "the tutorial of Perwadjyt allows the bridge")

    if (!load_bridges()) {
        game_load_mission(NEKHEN, 0)
    }
    check(bridge_allowed(), "the bridge from the first day")
    check(!scenario_building_allowed(int(BuildingType.unused_ship_bridge_83)), "no ship bridge")
    test_reload_city_session()
}
