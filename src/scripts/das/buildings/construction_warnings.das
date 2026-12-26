module construction_warnings

let road_access_exempt_types = fixed_array(
    BuildingType.small_statue, BuildingType.medium_statue, BuildingType.large_statue, BuildingType.well,
    BuildingType.water_lift, BuildingType.fort_charioteers, BuildingType.fort_archers, BuildingType.fort_infantry,
    BuildingType.mud_gatehouse, BuildingType.brick_gatehouse, BuildingType.gatehouse, BuildingType.mud_gatehouse_up,
    BuildingType.brick_gatehouse_up, BuildingType.decorative_gatehouse, BuildingType.tower_gatehouse,
    BuildingType.reserved_triumphal_arch_56, BuildingType.house_crude_hut,
    BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
    BuildingType.temple_complex_seth, BuildingType.temple_complex_bast, BuildingType.temple_complex_altar_amon,
    BuildingType.temple_complex_altar_anubis, BuildingType.temple_complex_altar_sebek,
    BuildingType.temple_complex_altar_maat, BuildingType.temple_complex_altar_isis,
    BuildingType.temple_complex_oracle_thoth, BuildingType.temple_complex_oracle_sekhmet,
    BuildingType.temple_complex_oracle_min, BuildingType.temple_complex_oracle_horus,
    BuildingType.temple_complex_oracle_hathor, BuildingType.small_stepped_pyramid,
    BuildingType.medium_stepped_pyramid, BuildingType.large_stepped_pyramid, BuildingType.stepped_pyramid_complex,
    BuildingType.grand_stepped_pyramid_complex, BuildingType.small_bent_pyramid, BuildingType.medium_bent_pyramid,
    BuildingType.small_pyramid, BuildingType.medium_pyramid, BuildingType.large_pyramid,
    BuildingType.pyramid_complex, BuildingType.grand_pyramid_complex, BuildingType.small_mudbrick_pyramid,
    BuildingType.medium_mudbrick_pyramid, BuildingType.large_mudbrick_pyramid,
    BuildingType.mudbrick_pyramid_complex, BuildingType.grand_mudbrick_pyramid_complex, BuildingType.small_mastaba,
    BuildingType.medium_mastaba, BuildingType.large_mastaba, BuildingType.sphinx, BuildingType.caesareum,
    BuildingType.alexandria_library, BuildingType.abu_simbel, BuildingType.pharos_lighthouse,
    BuildingType.mausoleum, BuildingType.small_obelisk, BuildingType.large_obelisk, BuildingType.sun_temple,
    BuildingType.small_royal_tomb, BuildingType.medium_royal_tomb
)

let shrine_types = fixed_array(
    BuildingType.shrine_osiris, BuildingType.shrine_ra, BuildingType.shrine_ptah, BuildingType.shrine_seth,
    BuildingType.shrine_bast
)

let undefended_types = fixed_array(
    BuildingType.temple_complex_osiris, BuildingType.temple_complex_ra, BuildingType.temple_complex_ptah,
    BuildingType.temple_complex_seth, BuildingType.temple_complex_bast, BuildingType.temple_osiris,
    BuildingType.temple_ra, BuildingType.temple_ptah, BuildingType.temple_seth, BuildingType.temple_bast,
    BuildingType.shrine_osiris, BuildingType.shrine_ra, BuildingType.shrine_ptah, BuildingType.shrine_seth,
    BuildingType.shrine_bast, BuildingType.bandstand, BuildingType.booth, BuildingType.senet_house,
    BuildingType.pavillion, BuildingType.conservatory, BuildingType.dance_school, BuildingType.juggler_school,
    BuildingType.police_station, BuildingType.personal_mansion, BuildingType.family_mansion,
    BuildingType.dynasty_mansion, BuildingType.architect_post, BuildingType.tax_collector, BuildingType.roadblock,
    BuildingType.firehouse, BuildingType.courthouse, BuildingType.village_palace, BuildingType.town_palace,
    BuildingType.village_palace_up, BuildingType.town_palace_up, BuildingType.city_palace, BuildingType.zoo
)

struct Material {
    industry : Resource
    stock : Resource
    product : Resource
    warning : string
    produce : Resource
    build : string
    import_res : Resource
    no_route : string = "#setup_trade_route_to_import"
    not_imported : string = "#overseer_of_commerce_to_import"
    both_no_route : string
    both_not_imported : string
}

struct FinishedGood {
    product : Resource
    raw : Resource
    warning : string
    build : string
    no_route : string
    not_imported : string
    import_only : bool
    raw_no_route : string
    raw_not_imported : string
    product_no_route : string = "#setup_trade_route_to_import"
    product_not_imported : string = "#overseer_of_commerce_to_import"
}

let clay = Material(
    industry = Resource.clay, stock = Resource.clay, warning = "#building_needs_clay",
    produce = Resource.clay, build = "#build_clay_pit", import_res = Resource.clay,
    both_no_route = "#import_clay_trade_route", both_not_imported = "#import_clay_overseer"
)

let straw = Material(
    industry = Resource.grain, stock = Resource.straw, warning = "#building_needs_straw",
    produce = Resource.grain, build = "#build_grain_farm", import_res = Resource.straw,
    both_no_route = "#import_straw_trade_route", both_not_imported = "#import_straw_overseer"
)

let lamp_oil = Material(
    industry = Resource.oil, stock = Resource.oil, warning = "#building_needs_oil", import_res = Resource.oil,
    both_no_route = "#import_oil_overseer", both_not_imported = "#import_oil_trade_route"
)

let lamp_pottery = Material(
    industry = Resource.pottery, stock = Resource.pottery, warning = "#building_needs_pottery",
    produce = Resource.pottery, build = "#build_potter", import_res = Resource.pottery,
    both_no_route = "#import_pottery_overseer", both_not_imported = "#import_pottery_trade_route"
)

let plain_stone = Material(
    industry = Resource.stone, stock = Resource.stone, warning = "#monument_needs_plain_stone",
    produce = Resource.stone, build = "#build_stone_quarry", import_res = Resource.stone,
    both_no_route = "#import_stone_trade_route", both_not_imported = "#import_stone_overseer"
)

let bricks = Material(
    industry = Resource.bricks, stock = Resource.bricks, warning = "#monument_needs_bricks",
    produce = Resource.bricks, build = "#build_brickworks", import_res = Resource.bricks,
    both_no_route = "#import_bricks_trade_route", both_not_imported = "#import_bricks_overseer"
)

let limestone = Material(
    industry = Resource.limestone, stock = Resource.limestone, warning = "#monument_needs_limestone",
    produce = Resource.limestone, build = "#build_limestone_quarry", import_res = Resource.limestone,
    both_no_route = "#import_limestone_trade_route", both_not_imported = "#import_limestone_overseer"
)

function add_types(var list : auto(ListType); types : BuildingType[]) {
    for (building_type in types) {
        list.push(building_type)
    }
}

function add_needed_building(var list : warning_requirement_list; placed, needed : BuildingType; text : string) {
    var row & = unsafe(list.add())
    with (row) {
        building = placed
        needs = needed
        warning = text
    }
}

function add_road_area(var list : warning_road_area_list; placed : BuildingType; tiles : int) {
    var row & = unsafe(list.add())
    with (row) {
        building = placed
        size = tiles
    }
}

function add_needed_stock(var list : warning_stock_list; placed : BuildingType; needed : Resource; text : string) {
    var row & = unsafe(list.add())
    with (row) {
        building = placed
        resource = needed
        warning = text
    }
}

function add_school(var list : warning_school_list; venue, needed : BuildingType; text : string) {
    var row & = unsafe(list.add())
    with (row) {
        building = venue
        school = needed
        warning = text
    }
}

function add_material(var list : warning_material_list; types : BuildingType[]; m : Material) {
    var row & = unsafe(list.add())
    with (row) {
        buildings.add_types(types)
        industry = m.industry
        stock = m.stock
        product = m.product
        warning = m.warning
        produce = m.produce
        build = m.build
        import_res = m.import_res
        no_route = m.no_route
        not_imported = m.not_imported
    }
}

function fill(var input : construction_warning_input; m : Material) {
    with (input) {
        industry = m.industry
        stock = m.stock
        warning = m.warning
        produce = m.produce
        build = m.build
        import_res = m.import_res
        no_route = m.no_route
        not_imported = m.not_imported
        both_no_route = m.both_no_route
        both_not_imported = m.both_not_imported
    }
}

function add_two_inputs(var list : warning_two_inputs_list; types : BuildingType[]; made : Resource; text : string; a, b : Material) {
    var row & = unsafe(list.add())
    with (row) {
        buildings.add_types(types)
        product = made
        warning = text
        first.fill(a)
        second.fill(b)
    }
}

function add_finished_good(var list : warning_finished_good_list; types : BuildingType[]; good : FinishedGood) {
    var row & = unsafe(list.add())
    with (row) {
        buildings.add_types(types)
        product = good.product
        raw = good.raw
        warning = good.warning
        build = good.build
        no_route = good.no_route
        not_imported = good.not_imported
        import_only = good.import_only
        raw_no_route = good.raw_no_route
        raw_not_imported = good.raw_not_imported
        product_no_route = good.product_no_route
        product_not_imported = good.product_not_imported
    }
}

function add_raw_materials(var list : warning_material_list) {
    list.add_material(fixed_array(BuildingType.brewery_workshop), Material(
        industry = Resource.barley, stock = Resource.barley, product = Resource.beer, warning = "#needs_barley",
        produce = Resource.barley, build = "#build_barley_farm", import_res = Resource.barley))
    list.add_material(fixed_array(BuildingType.weaver_workshop), Material(
        industry = Resource.flax, stock = Resource.flax, product = Resource.linen, warning = "#building_needs_flax",
        produce = Resource.flax, build = "#build_flax_farm", import_res = Resource.flax))
    list.add_material(fixed_array(BuildingType.jewels_workshop), Material(
        industry = Resource.gems, stock = Resource.gems, product = Resource.luxury_goods, warning = "#needs_gems",
        produce = Resource.gems, build = "#build_gem_mine", import_res = Resource.gems))
    list.add_material(fixed_array(BuildingType.pottery_workshop), Material(
        industry = Resource.clay, stock = Resource.clay, product = Resource.pottery, warning = "#building_needs_clay",
        produce = Resource.clay, build = "#build_clay_pit", import_res = Resource.clay))
    list.add_material(fixed_array(BuildingType.papyrus_workshop), Material(
        industry = Resource.reeds, stock = Resource.reeds, product = Resource.papyrus, warning = "#building_needs_reeds",
        produce = Resource.reeds, build = "#build_reed_gatherer", import_res = Resource.reeds))
    list.add_material(fixed_array(BuildingType.paint_workshop), Material(
        industry = Resource.henna, stock = Resource.henna, product = Resource.paint, warning = "#building_needs_henna",
        produce = Resource.henna, build = "#build_henna_farm", import_res = Resource.henna,
        no_route = "#import_henna_trade_route", not_imported = "#import_henna_overseer"))
    list.add_material(fixed_array(BuildingType.cattle_ranch), straw)
    list.add_material(fixed_array(BuildingType.carpenters_guild), Material(
        industry = Resource.timber, stock = Resource.timber, warning = "#building_needs_wood",
        produce = Resource.timber, build = "#build_wood_cutter", import_res = Resource.timber))
    list.add_material(fixed_array(BuildingType.sun_temple, BuildingType.mausoleum), Material(
        industry = Resource.sandstone, stock = Resource.sandstone, warning = "#monument_needs_sandstone",
        produce = Resource.sandstone, build = "#build_sandstone_quarry", import_res = Resource.sandstone))
    list.add_material(fixed_array(
        BuildingType.small_stepped_pyramid, BuildingType.medium_stepped_pyramid, BuildingType.large_stepped_pyramid,
        BuildingType.stepped_pyramid_complex, BuildingType.grand_stepped_pyramid_complex), plain_stone)
    list.add_material(fixed_array(BuildingType.small_mastaba, BuildingType.medium_mastaba, BuildingType.large_mastaba), bricks)
    list.add_material(fixed_array(BuildingType.pharos_lighthouse, BuildingType.caesareum, BuildingType.alexandria_library), Material(
        stock = Resource.marble, warning = "#monument_needs_marble", import_res = Resource.marble))
    list.add_material(fixed_array(BuildingType.alexandria_library), Material(
        industry = Resource.copper, stock = Resource.copper, warning = "#monument_needs_copper", import_res = Resource.copper))
    list.add_material(fixed_array(BuildingType.caesareum), Material(
        industry = Resource.granite, stock = Resource.granite, warning = "#monument_needs_granite", import_res = Resource.granite))
}

function add_double_materials(var list : warning_two_inputs_list) {
    list.add_two_inputs(fixed_array(BuildingType.bricks_workshop), Resource.bricks, "#building_needs_clay_and_straw", clay, straw)
    list.add_two_inputs(fixed_array(BuildingType.lamp_workshop), Resource.lamps, "#building_needs_oil_and_pottery", lamp_oil, lamp_pottery)
    list.add_two_inputs(fixed_array(
        BuildingType.small_bent_pyramid, BuildingType.medium_bent_pyramid, BuildingType.small_pyramid,
        BuildingType.medium_pyramid, BuildingType.large_pyramid, BuildingType.pyramid_complex,
        BuildingType.grand_pyramid_complex), Resource.none, "#monument_needs_stone_and_limestone", plain_stone, limestone)
    list.add_two_inputs(fixed_array(
        BuildingType.small_mudbrick_pyramid, BuildingType.medium_mudbrick_pyramid,
        BuildingType.large_mudbrick_pyramid, BuildingType.mudbrick_pyramid_complex,
        BuildingType.grand_mudbrick_pyramid_complex), Resource.none, "#monument_needs_bricks_and_limestone", bricks, limestone)
}

function add_finished_goods(var list : warning_finished_good_list) {
    list.add_finished_good(fixed_array(BuildingType.senet_house), FinishedGood(
        product = Resource.beer, raw = Resource.barley, warning = "#building_needs_beer", build = "#build_brewery",
        no_route = "#build_brewery_or_import_beer_route", not_imported = "#build_brewery_or_import_beer",
        raw_no_route = "#import_barley_trade_route", raw_not_imported = "#import_barley_overseer"))
    list.add_finished_good(fixed_array(BuildingType.scribal_school, BuildingType.library), FinishedGood(
        product = Resource.papyrus, raw = Resource.reeds, warning = "#needs_papyrus", build = "#build_papyrus_maker",
        no_route = "#build_papyrus_maker_or_import_route", not_imported = "#build_papyrus_maker_or_import",
        import_only = true,
        raw_no_route = "#import_reeds_trade_route", raw_not_imported = "#import_reeds_overseer"))
    list.add_finished_good(fixed_array(BuildingType.mortuary), FinishedGood(
        product = Resource.linen, raw = Resource.flax, warning = "#building_needs_linen", build = "#build_weaver",
        no_route = "#build_weaver_or_import_linen_route", not_imported = "#build_weaver_or_import_linen",
        raw_no_route = "#import_flax_trade_route", raw_not_imported = "#import_flax_overseer"))
}

[config_table]
function construction_warning_rules(var t : construction_warnings_t_static_params) {
    with (t) {
        min_population = 300
        min_workers_needed = 10
        max_unemployment_percent = 10
        min_food_produced_percent = 96
        max_problem_messages = 3

        road_access = "#needs_road_access"
        shrine_road_access = "#shrines_near_road_required"
        workers = "#city_needs_more_workers"
        no_troops = "#no_troops_for_defense"
        wall_patrol = "#must_be_next_to_wall_for_patrol"
        eating_more_than_produced = "#people_eating_more_than_produced"
        too_few_jobs = "#too_few_jobs_for_population"
        low_food = "#low_food_levels"

        road_access_exempt.add_types(road_access_exempt_types)
        road_access_area.add_road_area(BuildingType.storage_yard, 3)
        road_access_area.add_road_area(BuildingType.storage_yard_up, 3)
        shrines.add_types(shrine_types)
        workers_exempt.push(BuildingType.well)
        defense.add_types(undefended_types)
        wall_patrol_types.add_types(fixed_array(BuildingType.mud_tower, BuildingType.brick_tower, BuildingType.tower))

        requires_building.add_needed_building(BuildingType.granary, BuildingType.bazaar, "#build_bazaars_to_distribute_food")
        requires_building.add_needed_building(BuildingType.fort_charioteers, BuildingType.recruiter, "#needs_recruiter_to_conscript")
        requires_building.add_needed_building(BuildingType.fort_archers, BuildingType.recruiter, "#needs_recruiter_to_conscript")
        requires_building.add_needed_building(BuildingType.fort_infantry, BuildingType.recruiter, "#needs_recruiter_to_conscript")
        requires_stock.add_needed_stock(BuildingType.recruiter, Resource.weapons, "#soldiers_need_supplies_of_weapons")

        venue_schools.add_school(BuildingType.booth, BuildingType.juggler_school, "#build_jugglers_school")
        venue_schools.add_school(BuildingType.bandstand, BuildingType.juggler_school, "#build_jugglers_school")
        venue_schools.add_school(BuildingType.bandstand, BuildingType.conservatory, "#venue_build_conservatory")
        venue_schools.add_school(BuildingType.pavillion, BuildingType.juggler_school, "#build_jugglers_school")
        venue_schools.add_school(BuildingType.pavillion, BuildingType.conservatory, "#venue_build_conservatory")
        venue_schools.add_school(BuildingType.pavillion, BuildingType.dance_school, "#venue_build_dance_school")
    }
    t.raw_materials.add_raw_materials()
    t.two_inputs.add_double_materials()
    t.finished_goods.add_finished_goods()
}
