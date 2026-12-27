module build_menu

require engine_natives
require game/script_events
require game/city/monument_rating

let MENU_SIZE = 36
let VACANT_LOT = BuildingType.house_crude_hut

struct BuildMenu {
    menu : BuildingType
    icon : int
    items : BuildingType[MENU_SIZE]
}

let BUILD_MENUS = fixed_array(
    build_menu_of(BuildingType.menu_vacant_house, 1, fixed_array(VACANT_LOT)),
    build_menu_of(BuildingType.menu_clear_land, 9, fixed_array(BuildingType.clear_land)),
    build_menu_of(BuildingType.menu_road, 5, fixed_array(BuildingType.road)),
    build_menu_of(BuildingType.menu_water_crossings, 8, fixed_array(BuildingType.low_bridge, BuildingType.ferry)),
    build_menu_of(BuildingType.menu_health, 4, fixed_array(
        BuildingType.well,
        BuildingType.water_supply,
        BuildingType.dentist,
        BuildingType.apothecary,
        BuildingType.physician,
        BuildingType.mortuary
    )),
    build_menu_of(BuildingType.menu_religion, 7, fixed_array(
        BuildingType.menu_shrines,
        BuildingType.menu_temples,
        BuildingType.menu_temple_complex,
        BuildingType.menu_monuments,
        BuildingType.festival_square
    )),
    build_menu_of(BuildingType.menu_education, 11, fixed_array(BuildingType.scribal_school, BuildingType.library)),
    build_menu_of(BuildingType.menu_entertainment, 3, fixed_array(
        BuildingType.booth,
        BuildingType.bandstand,
        BuildingType.pavillion,
        BuildingType.senet_house,
        BuildingType.juggler_school,
        BuildingType.conservatory,
        BuildingType.dance_school,
        BuildingType.zoo,
        BuildingType.bullfight_school
    )),
    build_menu_of(BuildingType.menu_administration, 8, fixed_array(
        BuildingType.firehouse,
        BuildingType.architect_post,
        BuildingType.police_station,
        BuildingType.tax_collector,
        BuildingType.courthouse,
        BuildingType.industry_office,
        BuildingType.village_palace,
        BuildingType.town_palace,
        BuildingType.city_palace,
        BuildingType.personal_mansion,
        BuildingType.family_mansion,
        BuildingType.dynasty_mansion,
        BuildingType.roadblock,
        BuildingType.menu_water_crossings,
        BuildingType.menu_beautification
    )),
    build_menu_of(BuildingType.menu_beautification, 8, fixed_array(
        BuildingType.gardens,
        BuildingType.plaza,
        BuildingType.small_statue,
        BuildingType.medium_statue,
        BuildingType.large_statue
    )),
    build_menu_of(BuildingType.menu_security, 12, fixed_array(
        BuildingType.menu_defenses,
        BuildingType.recruiter,
        BuildingType.menu_forts,
        BuildingType.military_academy,
        BuildingType.weaponsmith,
        BuildingType.chariots_workshop,
        BuildingType.warship_wharf,
        BuildingType.transport_wharf
    )),
    build_menu_of(BuildingType.menu_industry, 6, fixed_array(
        BuildingType.menu_raw_materials,
        BuildingType.jewels_workshop,
        BuildingType.pottery_workshop,
        BuildingType.brewery_workshop,
        BuildingType.weaver_workshop,
        BuildingType.papyrus_workshop,
        BuildingType.bricks_workshop,
        BuildingType.lamp_workshop,
        BuildingType.paint_workshop,
        BuildingType.shipwright,
        BuildingType.menu_consturction_guilds
    )),
    build_menu_of(BuildingType.menu_farms, 10, fixed_array(
        BuildingType.grain_farm,
        BuildingType.barley_farm,
        BuildingType.flax_farm,
        BuildingType.lettuce_farm,
        BuildingType.pomegranates_farm,
        BuildingType.chickpeas_farm,
        BuildingType.henna_farm,
        BuildingType.figs_farm
    )),
    build_menu_of(BuildingType.menu_raw_materials, 6, fixed_array(
        BuildingType.clay_pit,
        BuildingType.gemstone_mine,
        BuildingType.gold_mine,
        BuildingType.copper_mine,
        BuildingType.stone_quarry,
        BuildingType.limestone_quarry,
        BuildingType.granite_quarry,
        BuildingType.sandstone_quarry,
        BuildingType.reed_gatherer,
        BuildingType.wood_cutters
    )),
    build_menu_of(BuildingType.menu_consturction_guilds, 6, fixed_array(
        BuildingType.carpenters_guild,
        BuildingType.bricklayers_guild,
        BuildingType.stonemasons_guild,
        BuildingType.artisans_guild
    )),
    build_menu_of(BuildingType.menu_temples, 7, fixed_array(
        BuildingType.temple_osiris,
        BuildingType.temple_ra,
        BuildingType.temple_ptah,
        BuildingType.temple_seth,
        BuildingType.temple_bast
    )),
    BuildMenu(menu = BuildingType.menu_large_temples, icon = 7),
    build_menu_of(BuildingType.menu_temple_complex, 7, fixed_array(
        BuildingType.temple_complex_osiris,
        BuildingType.temple_complex_ra,
        BuildingType.temple_complex_ptah,
        BuildingType.temple_complex_seth,
        BuildingType.temple_complex_bast,
        BuildingType.temple_complex_altar_amon,
        BuildingType.temple_complex_oracle_thoth,
        BuildingType.temple_complex_altar_anubis,
        BuildingType.temple_complex_oracle_sekhmet,
        BuildingType.temple_complex_altar_sebek,
        BuildingType.temple_complex_oracle_min,
        BuildingType.temple_complex_altar_maat,
        BuildingType.temple_complex_oracle_horus,
        BuildingType.temple_complex_altar_isis,
        BuildingType.temple_complex_oracle_hathor
    )),
    build_menu_of(BuildingType.menu_forts, 12, fixed_array(
        BuildingType.fort_infantry,
        BuildingType.fort_archers,
        BuildingType.fort_charioteers
    )),
    build_menu_of(BuildingType.menu_food, 10, fixed_array(
        BuildingType.menu_farms,
        BuildingType.water_lift,
        BuildingType.irrigation_ditch,
        BuildingType.dike,
        BuildingType.fishing_wharf,
        BuildingType.cattle_ranch,
        BuildingType.hunting_lodge,
        BuildingType.work_camp
    )),
    build_menu_of(BuildingType.menu_distribution, 2, fixed_array(
        BuildingType.granary,
        BuildingType.food_mill,
        BuildingType.bazaar,
        BuildingType.storage_yard,
        BuildingType.dock,
        BuildingType.dock_up
    )),
    build_menu_of(BuildingType.menu_shrines, 7, fixed_array(
        BuildingType.shrine_osiris,
        BuildingType.shrine_ra,
        BuildingType.shrine_ptah,
        BuildingType.shrine_seth,
        BuildingType.shrine_bast
    )),
    build_menu_of(BuildingType.menu_monuments, 7, fixed_array(
        BuildingType.small_mastaba,
        BuildingType.medium_mastaba,
        BuildingType.large_mastaba,
        BuildingType.small_royal_tomb,
        BuildingType.medium_royal_tomb,
        BuildingType.small_stepped_pyramid,
        BuildingType.medium_stepped_pyramid,
        BuildingType.large_stepped_pyramid,
        BuildingType.stepped_pyramid_complex,
        BuildingType.grand_stepped_pyramid_complex,
        BuildingType.small_bent_pyramid,
        BuildingType.medium_bent_pyramid,
        BuildingType.small_mudbrick_pyramid,
        BuildingType.medium_mudbrick_pyramid,
        BuildingType.large_mudbrick_pyramid,
        BuildingType.mudbrick_pyramid_complex,
        BuildingType.grand_mudbrick_pyramid_complex,
        BuildingType.small_pyramid,
        BuildingType.medium_pyramid,
        BuildingType.large_pyramid,
        BuildingType.pyramid_complex,
        BuildingType.large_royal_tomb,
        BuildingType.grand_royal_tomb,
        BuildingType.pyramid,
        BuildingType.sphinx,
        BuildingType.small_obelisk,
        BuildingType.large_obelisk,
        BuildingType.sun_temple,
        BuildingType.mausoleum,
        BuildingType.alexandria_library,
        BuildingType.caesareum,
        BuildingType.pharos_lighthouse,
        BuildingType.abu_simbel
    )),
    build_menu_of(BuildingType.menu_defenses, 12, fixed_array(
        BuildingType.mud_wall,
        BuildingType.mud_tower,
        BuildingType.mud_gatehouse,
        BuildingType.tower_gatehouse,
        BuildingType.decorative_gatehouse,
        BuildingType.brick_wall,
        BuildingType.wall,
        BuildingType.brick_tower,
        BuildingType.tower,
        BuildingType.brick_gatehouse,
        BuildingType.gatehouse
    )),
    build_menu_of(BuildingType.menu_default, 12, fixed_array(
        BuildingType.well,
        BuildingType.road,
        BuildingType.clear_land,
        VACANT_LOT
    ))
)

struct FeatureBuilding {
    building : BuildingType
    feature : string
}

let FEATURE_BUILDINGS = fixed_array(
    FeatureBuilding(building = BuildingType.dike, feature = "gameplay_enhanced_flood_basins"),
    FeatureBuilding(building = BuildingType.food_mill, feature = "gameplay_enhanced_food_mill"),
    FeatureBuilding(building = BuildingType.industry_office, feature = "gameplay_enhanced_industry_office")
)

struct GoodBuilding {
    building : BuildingType
    good : Resource
}

let ON_WITH_GOOD = fixed_array(
    GoodBuilding(building = BuildingType.barley_farm, good = Resource.barley),
    GoodBuilding(building = BuildingType.flax_farm, good = Resource.flax),
    GoodBuilding(building = BuildingType.grain_farm, good = Resource.grain),
    GoodBuilding(building = BuildingType.lettuce_farm, good = Resource.lettuce),
    GoodBuilding(building = BuildingType.pomegranates_farm, good = Resource.pomegranates),
    GoodBuilding(building = BuildingType.chickpeas_farm, good = Resource.chickpeas),
    GoodBuilding(building = BuildingType.figs_farm, good = Resource.figs),
    GoodBuilding(building = BuildingType.henna_farm, good = Resource.henna),
    GoodBuilding(building = BuildingType.hunting_lodge, good = Resource.gamemeat),
    GoodBuilding(building = BuildingType.cattle_ranch, good = Resource.meat)
)

let OFF_WITHOUT_GOOD = fixed_array(
    GoodBuilding(building = BuildingType.fishing_wharf, good = Resource.fish),
    GoodBuilding(building = BuildingType.clay_pit, good = Resource.clay),
    GoodBuilding(building = BuildingType.wood_cutters, good = Resource.timber),
    GoodBuilding(building = BuildingType.reed_gatherer, good = Resource.reeds),
    GoodBuilding(building = BuildingType.stone_quarry, good = Resource.stone),
    GoodBuilding(building = BuildingType.limestone_quarry, good = Resource.limestone),
    GoodBuilding(building = BuildingType.granite_quarry, good = Resource.granite),
    GoodBuilding(building = BuildingType.sandstone_quarry, good = Resource.sandstone),
    GoodBuilding(building = BuildingType.copper_mine, good = Resource.copper),
    GoodBuilding(building = BuildingType.gemstone_mine, good = Resource.gems)
)

struct RankHomes {
    from_rank : int
    palace : BuildingType
    mansion : BuildingType
}

let RANK_HOMES = fixed_array(
    RankHomes(from_rank = 0, palace = BuildingType.village_palace, mansion = BuildingType.personal_mansion),
    RankHomes(from_rank = 6, palace = BuildingType.town_palace, mansion = BuildingType.family_mansion),
    RankHomes(from_rank = 8, palace = BuildingType.city_palace, mansion = BuildingType.dynasty_mansion)
)

struct GodBuildings {
    god : God
    temple : BuildingType
    shrine : BuildingType
}

let GOD_BUILDINGS = fixed_array(
    GodBuildings(god = God.god_osiris, temple = BuildingType.temple_osiris, shrine = BuildingType.shrine_osiris),
    GodBuildings(god = God.god_ra, temple = BuildingType.temple_ra, shrine = BuildingType.shrine_ra),
    GodBuildings(god = God.god_ptah, temple = BuildingType.temple_ptah, shrine = BuildingType.shrine_ptah),
    GodBuildings(god = God.god_seth, temple = BuildingType.temple_seth, shrine = BuildingType.shrine_seth),
    GodBuildings(god = God.god_bast, temple = BuildingType.temple_bast, shrine = BuildingType.shrine_bast)
)

function as_building(value : int) : BuildingType {
    return unsafe(reinterpret<BuildingType>(uint16(value)))
}

function build_menu_of(menu : BuildingType; icon : int; items : auto(T)[]) : BuildMenu {
    var result = BuildMenu(menu = menu, icon = icon)
    for (item, i in items, count()) {
        result.items[i] = item
    }
    return result
}

[script_call]
function is_build_menu(building : BuildingType) : bool {
    for (entry in BUILD_MENUS) {
        if (entry.menu == building) {
            return true
        }
    }
    return false
}

function build_menu_icon(menu : BuildingType) : int {
    for (entry in BUILD_MENUS) {
        if (entry.menu == menu) {
            return entry.icon
        }
    }
    return 0
}

function build_menu_items(menu : BuildingType) : BuildingType[MENU_SIZE] {
    for (entry in BUILD_MENUS) {
        if (entry.menu == menu) {
            return entry.items
        }
    }
    var nothing : BuildingType[MENU_SIZE]
    return nothing
}

function switch_building(building : BuildingType; on : bool) {
    build_menu().enabled[int(building)] = on
    scenario_building_allow(int(building), on)
}

[script_call]
function build_menu_enabled(building : BuildingType) : bool {
    for (entry in FEATURE_BUILDINGS) {
        if (entry.building == building && !game_feature(entry.feature)) {
            return false
        }
    }
    if (building == BuildingType.menu_temple_complex && temple_complex_finished()) {
        return false
    }
    return build_menu().enabled[int(building)] && monument_goal_free(building)
}

function temple_complex_finished() : bool {
    let id = city_temple_complex_id(0)
    if (id == 0 || game_feature("gameplay_change_multiple_temple_complexes")) {
        return false
    }
    var complex & = unsafe(get_building(id))
    return complex.temple_upgrade_built(false) && complex.temple_upgrade_built(true)
}

function build_menu_offers(building : BuildingType) : bool {
    return (building != BuildingType.none && build_menu_enabled(building)
        && (!is_build_menu(building) || build_menu_has_items(building)))
}

function build_menu_has_items(menu : BuildingType) : bool {
    for (item in build_menu_items(menu)) {
        if (build_menu_offers(item)) {
            return true
        }
    }
    return false
}

[script_call]
function build_menu_count(menu : BuildingType) : int {
    var count = 0
    for (item in build_menu_items(menu)) {
        count += build_menu_offers(item) ? 1 : 0
    }
    return count
}

function open_category(menu : BuildingType; on : bool) {
    if (on) {
        switch_building(menu, true)
    }
}

function open_categories(building : BuildingType) {
    let flags & = unsafe(building_params(building).flags)
    let raw_material = flags.is_extractor || flags.is_harvester
    open_category(BuildingType.menu_raw_materials, raw_material)
    open_category(BuildingType.menu_industry, raw_material || flags.is_workshop)
    open_category(BuildingType.menu_farms, flags.is_farm)
    open_category(BuildingType.menu_forts, flags.is_fort)
    open_category(BuildingType.menu_defenses, flags.is_defense)
    open_category(BuildingType.menu_shrines, flags.is_shrine)
    open_category(BuildingType.menu_temples, flags.is_temple)
    open_category(BuildingType.menu_temple_complex, flags.is_temple_complex)
    open_category(BuildingType.menu_consturction_guilds, flags.is_guild)
    open_category(BuildingType.menu_beautification, flags.is_beautification)
    open_category(BuildingType.menu_water_crossings, flags.is_water_crossing)
    open_category(BuildingType.menu_monuments, flags.is_monument)
    open_category(BuildingType.menu_education, flags.is_education)
}

function use_building(building : BuildingType; on : bool) {
    switch_building(building, on)
    if (building == BuildingType.dock) {
        build_menu().enabled[int(BuildingType.dock_up)] = on
    }
    if (on && !is_build_menu(building)) {
        open_categories(building)
    }
}

function switch_all_buildings(on : bool) {
    build_menu().clear()
    for (entry in BUILD_MENUS) {
        switch_building(entry.menu, on)
        for (item in entry.items) {
            if (item != BuildingType.none) {
                switch_building(item, on)
            }
        }
    }
}

function use_scenario_buildings() {
    build_menu().clear()
    for (i in range(length(build_menu().enabled))) {
        if (scenario_building_allowed(i)) {
            use_building(as_building(i), true)
        }
    }
    for (entry in ON_WITH_GOOD) {
        use_building(entry.building, city_can_produce_resource(int(entry.good)))
    }
    for (entry in OFF_WITHOUT_GOOD) {
        if (!city_can_produce_resource(int(entry.good))) {
            use_building(entry.building, false)
        }
    }
    if (!paint_possible()) {
        use_building(BuildingType.paint_workshop, false)
    }
    keep_homes_of_rank(mission().player_rank)
    update_temple_complexes()
}

function paint_possible() : bool {
    let henna = int(Resource.henna)
    return (city_can_produce_resource(henna) || city_resource_can_import(henna, false)
        || city_can_produce_resource(int(Resource.paint)))
}

function keep_homes_of_rank(rank : int) {
    var kept = 0
    for (homes, i in RANK_HOMES, count()) {
        kept = rank >= homes.from_rank ? i : kept
    }
    for (homes, i in RANK_HOMES, count()) {
        if (i != kept) {
            use_building(homes.palace, false)
            use_building(homes.mansion, false)
        }
    }
}

function hide_building(building : BuildingType; hidden : bool) {
    build_menu().hidden[int(building)] = hidden
}

function update_temple_complexes() {
    if (game_feature("gameplay_change_multiple_temple_complexes")) {
        return
    }
    let id = city_temple_complex_id(0)
    for (i in 0..city_temple_complex_types_count()) {
        build_menu().hidden[city_temple_complex_type_at(i)] = id != 0
    }
    if (id == 0) {
        for (i in range(length(build_menu().hidden))) {
            let needs & = unsafe(building_params(as_building(i)).needs)
            if (needs.altar || needs.oracle) {
                build_menu().hidden[i] = true
            }
        }
        return
    }
    var complex & = unsafe(get_building(id))
    for (oracle in fixed_array(false, true)) {
        let built = complex.temple_upgrade_built(oracle)
        for (i in 0..complex.temple_upgrades_count(oracle)) {
            hide_building(complex.temple_upgrade_at(oracle, i), built)
        }
    }
}

function use_feature_buildings() {
    for (entry in FEATURE_BUILDINGS) {
        use_building(entry.building, game_feature(entry.feature))
    }
}

[on_event]
function on_menu_update(ev : event_building_menu_update) {
    if (ev.stage == "apply_enhanced") {
        use_feature_buildings()
        return
    }
    if (ev.stage == "disable_all") {
        switch_all_buildings(false)
    } elif (ev.stage == "stage_normal") {
        use_scenario_buildings()
    } elif (ev.stage == "enable_all") {
        switch_all_buildings(true)
    }
    for (item in build_menu_items(BuildingType.menu_default)) {
        if (item != BuildingType.none) {
            use_building(item, true)
        }
    }
    if (ev.stage != "disable_all") {
        use_feature_buildings()
    }
}

[on_event]
function on_god_status(ev : event_religion_god_status_update) {
    for (entry in GOD_BUILDINGS) {
        if (entry.god == ev.god) {
            use_building(entry.temple, int(ev.status) != 0)
            use_building(entry.shrine, int(ev.status) != 0)
        }
    }
}

[on_event]
function on_use_building(ev : event_use_building) {
    use_building(ev.kind, ev.en)
}

[on_event]
function on_submenu_changed(ev : event_build_menu_submenu_changed) {
    build_menu().opened = ev.submenu
}

[script_call]
function unique_building_built(building : BuildingType) : bool {
    if (!building_params(building).is_unique) {
        return false
    }
    if (building == BuildingType.personal_mansion || building == BuildingType.family_mansion
        || building == BuildingType.dynasty_mansion) {
        return city_get_mansion_id() > 0
    }
    if (building == BuildingType.village_palace || building == BuildingType.town_palace
        || building == BuildingType.city_palace || building == BuildingType.village_palace_up
        || building == BuildingType.town_palace_up) {
        return city_get_palace_id() > 0
    }
    if (building == BuildingType.military_academy || building == BuildingType.military_academy_2
        || building == BuildingType.military_academy_3) {
        return (total_buildings(BuildingType.military_academy) + total_buildings(BuildingType.military_academy_2)
            + total_buildings(BuildingType.military_academy_3)) > 0
    }
    return total_buildings(building) > 0
}

function total_buildings(building : BuildingType) : int {
    return city_count_total_buildings(int(building))
}

function switch_menu(menu : BuildingType) {
    if (build_menu().opened != menu) {
        build_menu().opened = menu
        emit(event_build_menu_submenu_changed(submenu = menu))
    }
}

function enter_build_menu(menu : BuildingType) {
    switch_menu(menu)
    emit(event_city_building_mode(value = int(BuildingType.none)))
    update_temple_complexes()
    emit(event_building_change_mode(pack = int(Pack.general), id = 117, offset = build_menu_icon(menu)))
}

function leave_build_menu() {
    switch_menu(BuildingType.none)
    emit(event_city_building_mode(value = int(BuildingType.none)))
    ui_window_city_show()
}

[script_call]
function open_build_menu(menu : BuildingType) {
    build_menu().requested = menu
    if (menu == BuildingType.menu_vacant_house || menu == BuildingType.menu_clear_land
        || menu == BuildingType.menu_road) {
        enter_build_menu(menu)
        choose_menu_item(build_menu_items(menu)[0])
        return
    }
    window_show_by_id("build_menu_widget")
}

[script_call]
function choose_menu_item(item : BuildingType) {
    forget_pointed_tile()
    if (unique_building_built(item)) {
        return
    }
    if (is_build_menu(item)) {
        switch_menu(item)
        ui_city_planner_reset()
        return
    }
    emit(event_city_building_mode(value = int(item)))
    ui_window_city_show()
}
