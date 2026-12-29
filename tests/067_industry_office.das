require tests/integral_test

// Industry office (gameplay_enhanced_industry_office, default off): with papyrus, workers and a road it manages
// the workshops in its radius, not storages and guilds, and can mothball and resume them all.

let FEATURE = "gameplay_enhanced_industry_office"
let OFFICE = BuildingType.industry_office

function set_office_feature(on : bool) {
    set_feature(FEATURE, on)
    emit(event_building_menu_update(stage = "apply_enhanced"))
    test_process_events()
}

function manages(office, workshop : int) : bool {
    for (i in range(managed_industry_count(office))) {
        if (managed_industry_id(office, i) == workshop) {
            return true
        }
    }
    return false
}

function check_state(id : int; want : BuildingState; what : string) {
    check_equal(get_building(id).state, want, what)
}

[export]
function run_test() {
    test_ensure_city_session()
    let feature = game_feature_get_bool(FEATURE)
    check(!game_feature_default_bool(FEATURE), "the feature is off by default")
    set_office_feature(false)
    check(!build_menu_enabled(OFFICE), "no office in the menu without the feature")
    set_office_feature(true)
    check(build_menu_enabled(OFFICE), "the office is in the menu with the feature")

    let center = map_center()
    let office = create_building(OFFICE, center)
    let pottery = create_building(BuildingType.pottery_workshop, center + int2(2, 0))
    let brewery = create_building(BuildingType.brewery_workshop, center + int2(3, 0))
    let far = create_building(BuildingType.weaponsmith, center + int2(40, 0))
    let yard = create_building(BuildingType.storage_yard, center + int2(0, 2))
    let guild = create_building(BuildingType.artisans_guild, center + int2(2, 2))

    var office_building = building_at(office)
    office_building.consume_resource(Resource.papyrus, -100)
    test_building_set_workers(office, 10)
    set_building_property(office, "has_road_access", true)
    check(industry_office_is_active(office), "the office works with papyrus, workers and a road")
    check(manages(office, pottery) && manages(office, brewery), "the office manages the workshops near it")
    check(!manages(office, far), "the weaponsmith is outside the radius")
    check(!manages(office, yard), "a storage yard is not managed")
    check(!manages(office, guild), "a guild is not managed")

    check(mothball_managed_industry(office, true) >= 2, "both workshops are mothballed")
    check_state(pottery, BuildingState.mothballed, "the mothballed pottery")
    check_state(brewery, BuildingState.mothballed, "the mothballed brewery")
    check_state(far, BuildingState.valid, "the far weaponsmith")
    check(manages(office, pottery) && manages(office, brewery), "mothballed workshops stay in the list")

    check(mothball_managed_industry(office, false) >= 2, "both workshops are resumed")
    check_state(pottery, BuildingState.valid, "the resumed pottery")
    check_state(brewery, BuildingState.valid, "the resumed brewery")

    office_building.consume_resource(Resource.papyrus, office_building.stored_resource(Resource.papyrus))
    check(!industry_office_is_active(office), "the office does not work without papyrus")
    check_equal(mothball_managed_industry(office, true), 0, "workshops mothballed without papyrus")
    check_state(pottery, BuildingState.valid, "the pottery without papyrus")

    set_office_feature(feature)
}
