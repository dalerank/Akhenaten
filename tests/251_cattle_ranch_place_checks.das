require tests/warnings

let RANCH = BuildingType.cattle_ranch
let NEEDS_STRAW = "#building_needs_straw"
let GRAIN_FARM = "#build_grain_farm"
let STRAW_IMPORT = ImportHints()

[export]
function run_test() {
    start_city()
    let hints <- [NEEDS_STRAW, GRAIN_FARM, STRAW_IMPORT.no_route, STRAW_IMPORT.not_imported]
    city_resource_set_produce(int(Resource.grain), false)
    warnings_after_placing(RANCH)
    check_warnings(hints, [NEEDS_STRAW, import_hint(Resource.straw, STRAW_IMPORT)], "without grain farms")

    city_resource_set_produce(int(Resource.grain), true)
    warnings_after_placing(RANCH)
    check_warnings(hints, [NEEDS_STRAW, GRAIN_FARM], "with grain farms possible")

    stock_yard(Resource.straw, 100)
    warnings_after_placing(RANCH)
    check_warnings(hints, array<string>(), "with straw in a yard")
}
