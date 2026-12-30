require tests/integral_test

let GUILD = BuildingType.stonemasons_guild

function check_listeners(guild : int; way : string) {
    check(test_planner_enter_build_mode(GUILD), "the build mode after {way}")
    test_planner_exit_build_mode()
    with_info_window(guild) {
        check(ui_window_is("window_building_info"), "the window of the guild after {way}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    let guild = create_building(GUILD)
    check_listeners(guild, "a map")

    save_and_load("498")
    test_process_events()
    check_listeners(guild, "a save")

    test_reload_city_session()
    check_listeners(create_building(GUILD), "the map again")
}
