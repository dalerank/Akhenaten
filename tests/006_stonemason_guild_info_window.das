require tests/integral_test

[export]
function run_test() {
    test_ensure_city_session()
    let guild = test_building_create(BuildingType.stonemasons_guild, -1, -1)
    if (!check(guild != 0, "the guild is created")) {
        return
    }

    test_show_tile_info(guild)
    test_pump_frames(10)
    window_go_back()
    test_pump_frames(2)

    check_log("[test-marker] window_show:stonemason_guild_info_window")
}
