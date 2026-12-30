require tests/venues

let KINDS = fixed_array(BuildingType.pottery_workshop, BuildingType.brewery_workshop, BuildingType.bricks_workshop,
    BuildingType.granary, BuildingType.storage_yard, BuildingType.bazaar, BuildingType.temple_osiris,
    BuildingType.apothecary, BuildingType.scribal_school)

function check_window(id : int; kind : BuildingType) {
    with_info_window(id) {
        check_equal(int(object_info_bid()), id, "the building of the window of {kind}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(1000000)
    for (kind in KINDS) {
        let id = test_building_place(kind)
        check_building_placed(id, kind)
        check_window(id, kind)
    }
    let center = map_center()
    check_window(place_venue(BuildingType.bandstand, center + int2(-14, -14), BANDSTAND_ROADS), BuildingType.bandstand)
    check_window(place_venue(BuildingType.booth, center + int2(10, -14), BOOTH_ROADS), BuildingType.booth)
    check_window(place_venue(BuildingType.pavillion, center + int2(-14, 10), PAVILION_ROADS), BuildingType.pavillion)
    test_pump_frames(480)
}
