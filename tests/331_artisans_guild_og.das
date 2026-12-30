require tests/integral_test

let GUILD = BuildingType.artisans_guild
let NEEDS = "#building_needs_clay_and_paint"
let CLAY_PIT = "#build_clay_pit"
let GUILD_TEXTS = 312

function place_guild() : int {
    test_construction_warnings_reset()
    let guild = test_building_place(GUILD)
    test_process_events()
    check_building_placed(guild, GUILD)
    return guild
}

function check_state(guild, workers, clay, paint, text : int) {
    building_at(guild).has_road_access = true
    building_at(guild).num_workers = workers
    for (resource, amount in fixed_array(Resource.clay, Resource.paint), fixed_array(clay, paint)) {
        building_at(guild).consume_resource(resource, building_at(guild).stored_resource(resource) - amount)
    }
    with_info_window(guild) {
        check_equal(string(test_info_ui_text("warning_text")), loc(GUILD_TEXTS, text),
            "the state with {workers} workers, {clay} clay and {paint} paint")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    for (level, workers in fixed_array(1, 0), fixed_array(20, 15)) {
        set_difficulty(level)
        check_equal(int(building_at(place_guild()).max_workers), workers, "the workers of a guild at the difficulty {level}")
    }

    let guild = place_guild()
    let staff = int(building_at(guild).max_workers)
    check_equal(test_construction_warning_count(NEEDS), 1, "the warning without clay and paint")
    let clay_hints = can_produce_resource(Resource.clay) ? 1 : 0
    check_equal(test_construction_warning_count(CLAY_PIT), clay_hints, "the hint of a clay pit")
    check_state(guild, 0, 0, 0, 2)
    check_state(guild, staff, 0, 0, 8)
    check_state(guild, staff, 0, 50, 9)
    check_state(guild, staff, 50, 50, 3)

    let yard = test_building_place(BuildingType.storage_yard)
    check_building_placed(yard, BuildingType.storage_yard)
    check(test_storage_yard_add_resource(yard, Resource.clay, 100), "the yard takes clay")
    check(test_storage_yard_add_resource(yard, Resource.paint, 100), "the yard takes paint")
    place_guild()
    check_equal(test_construction_warning_count(NEEDS), 0, "the warning with clay and paint in the city")
    check_equal(test_construction_warning_count(CLAY_PIT), 0, "the hint of a clay pit with clay in the city")
}
