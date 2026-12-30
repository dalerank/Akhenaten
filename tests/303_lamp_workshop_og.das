require tests/industry
require tests/warnings
require strings

let WORKSHOP = BuildingType.lamp_workshop
let NEEDS_BOTH = "#building_needs_oil_and_pottery"
let NEEDS_OIL = "#building_needs_oil"
let NEEDS_POTTERY = "#building_needs_pottery"
let OIL_OVERSEER = "#import_oil_overseer"
let POTTERY_OVERSEER = "#import_pottery_overseer"
let BUILD_POTTER = "#build_potter"
let SETUP_TRADE = "#setup_trade_route_to_import"

struct StaffText {
    workers : int
    text : int
}

let STAFF_TEXTS = fixed_array(
    StaffText(workers = 12, text = 6), StaffText(workers = 9, text = 7), StaffText(workers = 8, text = 8),
    StaffText(workers = 6, text = 8), StaffText(workers = 5, text = 9), StaffText(workers = 3, text = 9),
    StaffText(workers = 2, text = 10), StaffText(workers = 1, text = 10)
)

function check_model() {
    check_by_difficulty(WORKSHOP, "cost", fixed_array(20, 80, 100, 120, 150))
    check_by_difficulty(WORKSHOP, "fire_risk", fixed_array(4, 15, 20, 24, 30))
    check_by_difficulty(WORKSHOP, "damage_risk", fixed_array(0, 0, 0, 0, 0))
    check_by_difficulty(WORKSHOP, "laborers", fixed_array(12, 12, 12, 12, 12))
    check_equal(building_static_building_size(WORKSHOP), 2, "the size")
    check_equal(building_static_labor_category(WORKSHOP), int(LaborCategory.industry_commerce), "the labor category")
}

function check_hints(has_potter : bool; want : array<string>; what : string) {
    city_resource_set_produce(int(Resource.pottery), has_potter)
    warnings_after_placing(WORKSHOP)
    check_warnings([NEEDS_BOTH, NEEDS_OIL, NEEDS_POTTERY, OIL_OVERSEER, "#import_oil_trade_route", BUILD_POTTER,
        POTTERY_OVERSEER, "#import_pottery_trade_route", SETUP_TRADE, "#overseer_of_commerce_to_import"], want, what)
}

function check_all_hints() {
    start_city()
    for (resource in fixed_array(Resource.oil, Resource.pottery)) {
        check(!city_resource_can_import(int(resource), true), "no open route for {resource}")
    }
    check_hints(false, [NEEDS_BOTH, OIL_OVERSEER, POTTERY_OVERSEER], "without anything")
    check_hints(true, [NEEDS_BOTH, OIL_OVERSEER, BUILD_POTTER], "with potters possible")
    stock_yard(Resource.pottery, 100)
    check_hints(true, [NEEDS_OIL, SETUP_TRADE], "with pottery")
    stock_yard(Resource.oil, 100)
    check_hints(true, array<string>(), "with oil and pottery")

    start_city()
    stock_yard(Resource.oil, 100)
    check_hints(true, [NEEDS_POTTERY, BUILD_POTTER], "with oil and potters possible")
    check_hints(false, [NEEDS_POTTERY, SETUP_TRADE], "with oil")

    start_city()
    stock_yard(Resource.lamps, 100)
    check_hints(false, array<string>(), "with lamps in a yard")
}

function check_work() {
    start_city()
    var workshop = Workshop(id = create_building(WORKSHOP), product = Resource.lamps,
        materials <- [Resource.oil, Resource.pottery])
    let id = workshop.id
    staff_building(id, STAFF)
    add_goods(id, Resource.oil, LOAD)
    make_days(id, 1)
    check_equal(building_industry_progress(id), 0, "progress with oil alone")
    add_goods(id, Resource.pottery, LOAD)
    workshop.check_cycle()

    workshop.fill(50)
    test_building_update_day(id)
    check(building_at(id).play_animation, "some oil and some pottery keep the lamp maker working")
    building_at(id).consume_resource(Resource.pottery, 50)
    test_building_update_day(id)
    check(!building_at(id).play_animation, "no lamps without pottery")
    check_equal(test_sound_city_mark_building(id, 4), test_sound_city_channel("lamp_workshop"), "the ambient channel")
}

function check_staff_texts() {
    start_city()
    let id = create_building(WORKSHOP)
    test_building_force_road_access(id)
    add_goods(id, Resource.oil, LOAD)
    add_goods(id, Resource.pottery, LOAD)
    for (row in STAFF_TEXTS) {
        test_building_set_workers(id, row.workers)
        with_info_window(id) <| $() {
            check_equal(string(test_info_ui_text("warning_text")), loc(building_at(id).meta_text_id, row.text),
                "the text for {row.workers} workers")
        }
    }
}

[export]
function run_test() {
    check_model()
    check_all_hints()
    check_work()
    check_staff_texts()
}
