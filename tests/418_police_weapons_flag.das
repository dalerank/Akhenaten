require tests/law

// Enhanced police weapons. Without the feature, as in OG, a station has no use for weapons. With it a station without
// weapons sends its constable to the nearest storage yard that has some, the yard carts them to the station, every constable
// takes one and the window of the station shows the stock.

let CONSTABLE = FigureType.constable
let FEATURE = "gameplay_change_police_weapons"
let WEAPONS = Resource.weapons
let YARD_OFFSET = int2(4, 2)

struct PoliceCity {
    station : LawPost
    yard : int
}

function build_city() : PoliceCity {
    test_reload_city_session()
    test_set_treasury(100000)
    let tile = map_center()
    let station = create_building(BuildingType.police_station, tile)
    let yard = create_building(BuildingType.storage_yard, tile + YARD_OFFSET)
    for (x in range(-2, 10)) {
        map_terrain_add(tile + int2(x, 1), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_building_set_road_access(station, tile.x, tile.y + 1)
    test_building_set_road_access(yard, tile.x + YARD_OFFSET.x, tile.y + 1)
    set_building_property(station, "distance_from_entry", 1)
    set_building_property(yard, "distance_from_entry", 2)
    test_building_set_workers(station, 6)
    test_building_set_workers(yard, 6)
    check(test_storage_yard_add_resource(yard, WEAPONS, 200), "weapons in the yard")
    return PoliceCity(station = LawPost(building = station, walker = CONSTABLE, tile = tile), yard = yard)
}

function stock(city : PoliceCity) : int {
    return building_at(city.station.building).stored_resource(WEAPONS)
}

function check_window(city : PoliceCity; shown : bool; what : string) {
    with_info_window(city.station.building) {
        check_equal(test_info_ui_enabled("weapon_stored"), shown ? 1 : 0, "the line of the weapons {what}")
        if (shown) {
            check_equal(test_info_ui_text("weapon_stored"), "{stock(city)}", "the weapons in the window {what}")
        }
    }
}

function check_without_feature(city : PoliceCity) {
    let in_yard = test_yards_stored(WEAPONS)
    check_law_action(city.station.send_walker(), LawAction.created, "a constable without the feature")
    for (_ in range(5)) {
        test_building_spawn_figure(city.yard)
    }
    check_equal(test_yards_stored(WEAPONS), in_yard, "weapons in the yard without the feature")
    check_equal(test_building_figure_id(city.yard, 0), 0, "the cart of the yard without the feature")
    check_window(city, false, "without the feature")
}

function check_errand(city : PoliceCity) {
    let constable = city.station.send_walker()
    check_law_action(constable, LawAction.going_for_weapons, "a constable of a station without weapons")
    for (_ in range(400)) {
        if (figure_get_action_state(constable) != int(LawAction.returning)) {
            test_figure_action_perform(constable)
        }
    }
    check_law_action(constable, LawAction.returning, "a constable that has been at the yard")
}

function check_delivery(city : PoliceCity) {
    test_building_spawn_figure(city.yard)
    let cart = test_building_figure_id(city.yard, 0)
    check(cart != 0, "the yard sends a cart")
    check_equal(test_figure_resource(cart), int(WEAPONS), "the load of the cart")
    for (_ in range(1000)) {
        if (stock(city) == 0) {
            test_figure_action_perform(cart)
        }
    }
    check(stock(city) > 0, "the cart brings weapons to the station")
}

function check_armed(city : PoliceCity) {
    let before = stock(city)
    check_law_action(city.station.send_walker(), LawAction.created, "a constable of a station with weapons")
    check_equal(stock(city), before - 1, "weapons after a constable takes one")
    check_window(city, true, "with the feature")
}

[export]
function run_test() {
    set_feature("gameplay_enhanced_walker_spawn_boost", false)
    set_feature(FEATURE, false)
    let city = build_city()
    check_without_feature(city)
    remove_walkers(CONSTABLE)
    set_feature(FEATURE, true)
    check_errand(city)
    check_delivery(city)
    remove_walkers(CONSTABLE)
    check_armed(city)
}
