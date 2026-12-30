require tests/warnings

let WORKSHOP = BuildingType.pottery_workshop
let NEEDS_CLAY = "#building_needs_clay"
let CLAY_PIT = "#build_clay_pit"
let CLAY_IMPORT = ImportHints()

[export]
function run_test() {
    start_city()
    let hints <- [NEEDS_CLAY, CLAY_PIT, CLAY_IMPORT.no_route, CLAY_IMPORT.not_imported]
    city_resource_set_produce(int(Resource.clay), false)
    warnings_after_placing(WORKSHOP)
    check_warnings(hints, [NEEDS_CLAY, import_hint(Resource.clay, CLAY_IMPORT)], "without clay pits")

    city_resource_set_produce(int(Resource.clay), true)
    warnings_after_placing(WORKSHOP)
    check_warnings(hints, [NEEDS_CLAY, CLAY_PIT], "with clay pits possible")

    stock_yard(Resource.clay, 100)
    warnings_after_placing(WORKSHOP)
    check_warnings(hints, array<string>(), "with clay in a yard")
}
