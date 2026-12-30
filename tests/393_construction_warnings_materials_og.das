require tests/warnings

struct Product {
    product : Resource
    raw : Resource
    build : string
    imports : ImportHints = ImportHints()
    raw_imports : ImportHints = ImportHints()
    as_needed_counts : bool = true
}

function hint_keys() : array<string> {
    return <- ["#no_troops_for_defense", "#building_needs_flax", "#build_flax_farm", "#building_needs_wood",
        "#build_wood_cutter", "#building_needs_clay_and_straw", "#building_needs_clay", "#building_needs_straw",
        "#build_clay_pit", "#build_grain_farm", "#import_clay_trade_route", "#import_clay_overseer",
        "#import_straw_trade_route", "#import_straw_overseer", "#building_needs_linen", "#build_weaver",
        "#build_weaver_or_import_linen", "#build_weaver_or_import_linen_route", "#import_flax_trade_route",
        "#import_flax_overseer", "#building_needs_beer", "#build_brewery", "#build_brewery_or_import_beer",
        "#build_brewery_or_import_beer_route", "#import_barley_trade_route", "#import_barley_overseer",
        "#needs_papyrus", "#build_papyrus_maker", "#build_papyrus_maker_or_import",
        "#build_papyrus_maker_or_import_route", "#import_reeds_trade_route", "#import_reeds_overseer",
        "#setup_trade_route_to_import", "#overseer_of_commerce_to_import"]
}

function has_seller(resource : Resource) : bool {
    return city_resource_can_import(int(resource), false)
}

function raw_hint(producer : Resource; build : string; resource : Resource; hints : ImportHints = ImportHints()) : string {
    return can_produce_resource(producer) ? build : import_hint(resource, hints)
}

function product_hint(goods : Product) : string {
    if (city_count_industry_total(int(goods.raw)) > 0) {
        return ""
    }
    let has_makers = city_count_industry_total(int(goods.product)) > 0
    if (!has_makers && (can_produce_resource(goods.raw) || has_seller(goods.raw))) {
        return has_seller(goods.product) ? import_hint(goods.product, goods.imports, goods.as_needed_counts) : goods.build
    }
    if (has_makers && has_seller(goods.raw)) {
        return import_hint(goods.raw, goods.raw_imports)
    }
    return has_seller(goods.product) ? import_hint(goods.product, ImportHints()) : ""
}

function check_hints(kind : BuildingType; want : array<string>) {
    warnings_after_placing(kind)
    check_warnings(hint_keys(), want, "{kind}")
}

[export]
function run_test() {
    start_city(10000000)
    check_hints(BuildingType.weaver_workshop,
        ["#building_needs_flax", raw_hint(Resource.flax, "#build_flax_farm", Resource.flax)])
    test_city_set_yards_stored(Resource.linen, 100)
    check_hints(BuildingType.weaver_workshop, array<string>())
    test_city_set_yards_stored(Resource.linen, 0)

    check_hints(BuildingType.carpenters_guild,
        ["#building_needs_wood", raw_hint(Resource.timber, "#build_wood_cutter", Resource.timber)])
    check_hints(BuildingType.bricks_workshop, ["#building_needs_clay_and_straw",
        raw_hint(Resource.clay, "#build_clay_pit", Resource.clay,
            ImportHints(no_route = "#import_clay_trade_route", not_imported = "#import_clay_overseer")),
        raw_hint(Resource.grain, "#build_grain_farm", Resource.straw,
            ImportHints(no_route = "#import_straw_trade_route", not_imported = "#import_straw_overseer"))])

    check_hints(BuildingType.mortuary, ["#building_needs_linen", product_hint(Product(product = Resource.linen,
        raw = Resource.flax, build = "#build_weaver",
        imports = ImportHints(no_route = "#build_weaver_or_import_linen_route",
            not_imported = "#build_weaver_or_import_linen"),
        raw_imports = ImportHints(no_route = "#import_flax_trade_route", not_imported = "#import_flax_overseer")))])
    check_hints(BuildingType.senet_house, ["#building_needs_beer", product_hint(Product(product = Resource.beer,
        raw = Resource.barley, build = "#build_brewery",
        imports = ImportHints(no_route = "#build_brewery_or_import_beer_route",
            not_imported = "#build_brewery_or_import_beer"),
        raw_imports = ImportHints(no_route = "#import_barley_trade_route", not_imported = "#import_barley_overseer")))])
    check_hints(BuildingType.library, ["#needs_papyrus", product_hint(Product(product = Resource.papyrus,
        raw = Resource.reeds, build = "#build_papyrus_maker", as_needed_counts = false,
        imports = ImportHints(no_route = "#build_papyrus_maker_or_import_route",
            not_imported = "#build_papyrus_maker_or_import"),
        raw_imports = ImportHints(no_route = "#import_reeds_trade_route", not_imported = "#import_reeds_overseer")))])
}
