require tests/integral_test

// A submenu group of the build menu (BuildingType.menu_*) never arms the planner, and an empty one is not offered: with the
// Farms group allowed and no crop, "Farms" armed the planner and the next click on the map had no building model. A
// building that becomes available opens its category.

struct MenuEntry {
    building : BuildingType
    category : BuildingType
}

let FARMS = BuildingType.menu_farms
let FOOD = BuildingType.menu_food
let WORK_CAMP = BuildingType.work_camp

let ENTRIES = fixed_array(
    MenuEntry(building = BuildingType.temple_ra, category = BuildingType.menu_temples),
    MenuEntry(building = BuildingType.shrine_ra, category = BuildingType.menu_shrines),
    MenuEntry(building = BuildingType.clay_pit, category = BuildingType.menu_raw_materials),
    MenuEntry(building = BuildingType.gold_mine, category = BuildingType.menu_raw_materials),
    MenuEntry(building = BuildingType.stone_quarry, category = BuildingType.menu_raw_materials),
    MenuEntry(building = BuildingType.wood_cutters, category = BuildingType.menu_raw_materials),
    MenuEntry(building = BuildingType.pottery_workshop, category = BuildingType.menu_industry),
    MenuEntry(building = BuildingType.barley_farm, category = BuildingType.menu_farms),
    MenuEntry(building = BuildingType.carpenters_guild, category = BuildingType.menu_consturction_guilds))

function allow_only_work_camp_and_farms_group() {
    for (kind in each_enum(BuildingType.none)) {
        scenario_building_allow(int(kind), false)
    }
    scenario_building_allow(int(FARMS), true)
    scenario_building_allow(int(WORK_CAMP), true)
    emit(event_building_menu_update(stage = "stage_normal"))
    test_process_events()
}

function check_planner_unarmed(what : string) {
    check_equal(city_planner_build_type(), BuildingType.none, "the planner after {what}")
}

function check_entry(entry : MenuEntry) {
    emit(event_building_menu_update(stage = "disable_all"))
    emit(event_use_building(kind = entry.building, en = true))
    test_process_events()
    check_equal(build_menu_count(entry.category), 1, "entries of {entry.category} with {entry.building}")
    check(build_menu_enabled(entry.category), "{entry.building} opens {entry.category}")
}

function check_workshop_advisors() {
    let weaponsmith = building_at(create_building(BuildingType.weaponsmith, map_center()))
    for (advisor, slot in fixed_array(Advisor.labor, Advisor.military, Advisor.none), count()) {
        check_equal(weaponsmith.info_advisor(slot), advisor, "the advisor {slot} of a weaponsmith")
    }
}

[export]
function run_test() {
    set_feature("gameplay_enhanced_flood_basins", false)
    test_reload_city_session()
    test_process_events()
    allow_only_work_camp_and_farms_group()
    check_equal(build_menu_count(FARMS), 0, "entries of the farms group")
    check_equal(build_menu_count(FOOD), 1, "entries of the food menu")
    check(build_menu_enabled(WORK_CAMP), "the work camp in the menu")

    open_build_menu(FOOD)
    test_pump_frames(2)
    choose_menu_item(FARMS)
    test_process_events()
    check_planner_unarmed("a click on the farms group")
    emit(event_city_building_mode(value = int(FARMS)))
    test_process_events()
    check_planner_unarmed("the event with the farms group")
    check_building_placed(test_building_place(WORK_CAMP), WORK_CAMP)

    for (entry in ENTRIES) {
        check_entry(entry)
    }
    check_workshop_advisors()
}
