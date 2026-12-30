module warnings shared public

require tests/land public

function warnings_after_placing(kind : BuildingType; tile : int2 = int2(-1)) : int {
    test_construction_warnings_reset()
    let id = tile.x < 0 ? test_building_place(kind) : test_building_place(kind, tile)
    test_process_events()
    check_building_placed(id, kind)
    return id
}

function check_warnings(keys : array<string>; want : array<string>; what : string) {
    for (key in keys) {
        var wanted = 0
        for (name in want) {
            wanted += name == key ? 1 : 0
        }
        check_equal(test_construction_warning_count(key), wanted, "the warning {key}, {what}")
    }
}

struct ImportHints {
    no_route : string = "#setup_trade_route_to_import"
    not_imported : string = "#overseer_of_commerce_to_import"
}

function import_hint(resource : Resource; hints : ImportHints; as_needed_counts : bool = true) : string {
    if (!city_resource_can_import(int(resource), true)) {
        return hints.no_route
    }
    let status = trade_status(resource)
    let is_imported = status == TradeStatus.import || as_needed_counts && status == TradeStatus.import_as_needed
    return is_imported ? "" : hints.not_imported
}

function stock_yard(resource : Resource; amount : int) {
    let yard = create_building(BuildingType.storage_yard)
    check(test_storage_yard_add_resource(yard, resource, amount), "the yard takes {resource}")
}
