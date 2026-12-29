require tests/integral_test

// OG scribal school (spawn_stock_walker): 5, 10, 25, 50 or 100 days between teachers by worker %, papyrus is paid when the
// teacher leaves, and without papyrus the days go on but no teacher comes. The oracle of Ptah makes teachers cheaper. A
// teacher sets 96 on inhabited houses only. Cost, fire, damage and max_service are those of the original.

let SCHOOL = BuildingType.scribal_school
let PTAH = BuildingType.temple_complex_ptah
let STAFF = 10
let DAYS_AT_FULL_STAFF = 5
let ORACLE_UPGRADE = 2
let TEACHER_COVERAGE = 96

let PAPYRUS = fixed_array(2, 5, 10, 20, 40)
let ORACLE_PERCENT = fixed_array(12, 60, 60, 70, 90)
let COST = fixed_array(30, 120, 150, 180, 225)
let FIRE_RISK = fixed_array(6, 25, 30, 36, 45)

function place_school() : int {
    let school = test_building_place(SCHOOL)
    check_building_placed(school, SCHOOL)
    for (x in range(3)) {
        map_terrain_add(building_tile(school) + int2(x, 2), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_check_kingdome_access()
    test_building_set_workers(school, STAFF)
    building_at(school).has_road_access = true
    building_at(school).figure_spawn_delay = 0
    return school
}

function teachers_after_day(school : int) : int {
    test_building_call(school, "spawn_figure")
    return test_count_figures(FigureType.teacher)
}

function papyrus(school : int) : int {
    return building_at(school).stored_resource(Resource.papyrus)
}

function add_papyrus(school, amount : int) {
    building_at(school).consume_resource(Resource.papyrus, -amount)
}

function papyrus_for_teacher(school : int) : int {
    test_building_set_figure_slot(school, int(BuildingSlot.service), 0)
    building_at(school).figure_spawn_delay = 100
    add_papyrus(school, 100)
    let stored = papyrus(school)
    test_building_call(school, "spawn_figure")
    return stored - papyrus(school)
}

function check_paid_on_spawn(school, cost : int) {
    for (day in range(10)) {
        check_equal(teachers_after_day(school), 0, "teachers without papyrus on day {day}")
    }
    check_equal(building_at(school).figure_spawn_delay, 10, "the days counted without papyrus")

    add_papyrus(school, 2 * cost)
    check_equal(teachers_after_day(school), 1, "teachers with papyrus")
    check_equal(papyrus(school), cost, "papyrus after the teacher")
    check_equal(building_at(school).figure_spawn_delay, 0, "the days after the teacher")
}

function check_delay_at_full_staff(school, cost : int) {
    add_papyrus(school, cost)
    let teachers = test_count_figures(FigureType.teacher)
    for (day in range(DAYS_AT_FULL_STAFF)) {
        check_equal(teachers_after_day(school), teachers, "teachers on day {day + 1}")
    }
    check_equal(teachers_after_day(school), teachers + 1, "teachers on day {DAYS_AT_FULL_STAFF + 1}")
}

function check_oracle_of_ptah(school, cost : int) {
    let temple = test_building_place(PTAH)
    check_building_placed(temple, PTAH)
    check_equal(city_temple_complex_id(int(PTAH)), temple, "the Ptah complex of the city")
    check_equal(papyrus_for_teacher(school), cost, "papyrus with a complex without an oracle")
    set_building_property(temple, "temple_complex_upgrades", ORACLE_UPGRADE)
    check_equal(papyrus_for_teacher(school), cost * ORACLE_PERCENT[difficulty_level()] / 100, "papyrus with the oracle")
}

function check_model() {
    for (difficulty, cost, fire_risk in count(), COST, FIRE_RISK) {
        check_equal(test_building_dcy(SCHOOL, "cost", difficulty), cost, "cost at difficulty {difficulty}")
        check_equal(test_building_dcy(SCHOOL, "fire_risk", difficulty), fire_risk, "fire risk at difficulty {difficulty}")
    }
    check_equal(test_building_dcy(SCHOOL, "damage_risk", 0), 0, "damage risk")
    check_equal(building_params(SCHOOL).max_service, 300, "max_service")
}

function check_coverage(school : int) {
    let center = map_center()
    let lived = create_building(BuildingType.house_crude_hut, center)
    let empty = create_building(BuildingType.house_crude_hut, center + int2(1, 0))
    check(test_house_set_population(lived, 10) > 0, "people in the house")
    set_building_property(lived, "school", 50)
    set_building_property(empty, "school", 0)

    let teacher = create_figure(FigureType.teacher, center + int2(0, 1))
    test_figure_set_home(teacher, school)
    check_equal(test_figure_provide_service(teacher), 1, "served house tiles")
    check_equal(test_building_property_int(lived, "school"), TEACHER_COVERAGE, "the coverage of the inhabited house")
    check_equal(test_building_property_int(empty, "school"), 0, "the coverage of the empty house")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    city_remove_figures(int(FigureType.teacher))
    let cost = PAPYRUS[difficulty_level()]
    let school = place_school()
    check_paid_on_spawn(school, cost)
    let second = place_school()
    check_delay_at_full_staff(second, cost)
    check_oracle_of_ptah(second, cost)
    check_model()
    check_coverage(school)
}
