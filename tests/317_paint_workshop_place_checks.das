require tests/warnings

let WORKSHOP = BuildingType.paint_workshop
let NEEDS_HENNA = "#building_needs_henna"
let HENNA_FARM = "#build_henna_farm"
let HENNA_IMPORT = ImportHints(no_route = "#import_henna_trade_route", not_imported = "#import_henna_overseer")

[export]
function run_test() {
    start_city()
    let hints <- [NEEDS_HENNA, HENNA_FARM, HENNA_IMPORT.no_route, HENNA_IMPORT.not_imported]
    city_resource_set_produce(int(Resource.henna), true)
    warnings_after_placing(WORKSHOP)
    check_warnings(hints, [NEEDS_HENNA, HENNA_FARM], "with henna farms possible")

    city_resource_set_produce(int(Resource.henna), false)
    warnings_after_placing(WORKSHOP)
    check_warnings(hints, [NEEDS_HENNA, import_hint(Resource.henna, HENNA_IMPORT)], "without henna farms")

    city_resource_set_produce(int(Resource.henna), true)
    stock_yard(Resource.paint, 100)
    warnings_after_placing(WORKSHOP)
    check_warnings(hints, array<string>(), "with paint in a yard")
}
