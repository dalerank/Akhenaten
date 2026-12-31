require tests/integral_test
require game/city/bookmarks

let TICKS = 2000
let BOOKMARK = int2(60, 61)

[export]
function run_test() {
    test_crt_srand(1)
    test_reload_city_session()
    test_set_treasury(100000)
    for (kind in fixed_array(BuildingType.storage_yard, BuildingType.granary, BuildingType.bazaar, BuildingType.firehouse,
            BuildingType.grain_farm)) {
        test_building_place(kind)
    }
    test_run_ticks(TICKS)
    test_process_events()

    set_bookmark(1, BOOKMARK)
    check_equal(test_save_roundtrip_file("280_roundtrip.svx"), "", "the chunks that differ after the load")
    check_equal(bookmarked_tile(1), BOOKMARK, "the bookmark after the load")
}
