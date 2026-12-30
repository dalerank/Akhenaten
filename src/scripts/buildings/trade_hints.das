module trade_hints

function is_imported(resource : Resource) : bool {
    let status = trade_status(resource)
    return status == TradeStatus.import || status == TradeStatus.import_as_needed
}

function hint_import(resource : Resource; no_route, not_imported : string) {
    if (!can_import_resource(resource)) {
        show_construction_warning(no_route)
    } elif (!is_imported(resource)) {
        show_construction_warning(not_imported)
    }
}
