require tests/tombs

let LIBRARY = BuildingType.alexandria_library
let CLICKED = int2(3, 4)

function carry_library(tile : int2) : int {
    start_monument_city()
    allow_building(LIBRARY)
    campaign_carry_clear()
    campaign_carry_set_monument(0, int(LIBRARY), tile.x, tile.y, 0, 0)
    check_equal(campaign_carry_monument_type(0), int(LIBRARY), "the monument to carry")
    campaign_carry_apply_monuments()
    test_pump_frames(2)
    let library = find_carried(LIBRARY)
    check(library != 0, "the library of the last mission stands in the city")
    return library
}

[export]
function run_test() {
    test_ensure_city_session()
    let library = carry_library(map_center())
    check_equal(building_tile(library), map_center() - CLICKED, "the tile of the carried library")

    campaign_carry_set_slot(0, 12, 1, 70)
    check_equal(campaign_carry_slot_figures(0), 12, "the troops to carry")
    campaign_carry_activate(0)
    check_equal(campaign_carry_slot_figures(0), 0, "the troops after the start of a mission without troops")
    check_equal(campaign_carry_pending_mask(), 0, "the troops that wait after the start of a mission without troops")
    check_equal(campaign_carry_monument_type(0), int(LIBRARY), "the monument after the start of a mission without troops")

    let off_the_map = map_size() - int2(2)
    check_not_equal(building_tile(carry_library(off_the_map)), off_the_map - CLICKED, "the tile of the library that did not fit")
}
