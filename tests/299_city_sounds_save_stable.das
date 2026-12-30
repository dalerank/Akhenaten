require tests/integral_test

let VIEWS = 300

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let granary = test_building_place(BuildingType.granary)
    check(granary != 0, "the granary is placed")
    let channel = test_sound_city_mark_building(granary, VIEWS)
    check(test_sound_city_channel_views(channel) >= VIEWS, "the channel {channel} has the views of the granary")
    check_equal(test_save_roundtrip("299_city_sounds.svx"), "", "the chunks that differ after the load")
}
