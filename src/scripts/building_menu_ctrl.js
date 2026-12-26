log_info("akhenaten: building menu ctrl started")

// The caches are first filled from the sidebar draw, which runs in the frame arena (memory=frame): an object
// created there must not be stored in this global, so they are created here once and only refilled.
var building_menu_ctrl = {
    enabled: {}
    visible: {}
    count_cache: {}
    submenu_ids: {}
    submenu_ids_ready: false
}

building_menu_ctrl.invalidate_counts = function() {
    for (var key in building_menu_ctrl.count_cache) {
        delete building_menu_ctrl.count_cache[key]
    }
}

building_menu_ctrl.is_submenu = function(type) {
    if (!building_menu_ctrl.submenu_ids_ready) {
        for (var i = 0; i < building_menu.length; i++) {
            building_menu_ctrl.submenu_ids[building_menu[i].id] = true
        }
        building_menu_ctrl.submenu_ids_ready = true
    }
    return !!building_menu_ctrl.submenu_ids[type]
}

building_menu_ctrl.set_all = function(en, sync_scenario) {
    building_menu_ctrl.enabled = {}
    building_menu_ctrl.visible = {}
    building_menu_ctrl.invalidate_counts()
    for (var i = 0; i < building_menu.length; i++) {
        var group = building_menu[i]
        building_menu_ctrl.enabled[group.id] = en
        if (sync_scenario) {
            __scenario_building_allow(group.id, en)
        }
        for (var j = 0; j < group.items.length; j++) {
            building_menu_ctrl.enabled[group.items[j]] = en
            if (sync_scenario) {
                __scenario_building_allow(group.items[j], en)
            }
        }
    }
}

building_menu_ctrl.set_visible = function(type, vis) {
    building_menu_ctrl.visible[type] = vis
}

building_menu_ctrl.is_visible = function(type) {
    var v = building_menu_ctrl.visible[type]
    return (v === undefined || v === null) ? true : v
}

building_menu_ctrl.is_enabled = function(type) {
    // Enhanced dikes: hide from menus while the flood-basins flag is off.
    if (type == BUILDING_DIKE && !game_features.gameplay_enhanced_flood_basins) {
        return false
    }
    if (type == BUILDING_FOOD_MILL && !game_features.gameplay_enhanced_food_mill) {
        return false
    }
    if (type == BUILDING_INDUSTRY_OFFICE && !game_features.gameplay_enhanced_industry_office) {
        return false
    }
    var e = building_menu_ctrl.enabled[type]
    return (e !== undefined && e !== null) ? (e && __das_call("monument_goal_free", type)) : false
}

building_menu_ctrl.use_building = function(type, en) {
    if (en == undefined) {
        en = true
    }
    building_menu_ctrl.enabled[type] = en

    if (type == BUILDING_DOCK) {
        building_menu_ctrl.enabled[BUILDING_DOCK_UP] = en
    }
    building_menu_ctrl.invalidate_counts()
    __scenario_building_allow(type, en)

    function show_category(type, en) {
        if (en) building_menu_ctrl.use_building(type, true)
    }

    if (en && !building_menu_ctrl.is_submenu(type)) {
        var params = city.get_building_params_by_type(type)
        var is_harvester = (params.flag("is_extractor") || params.flag("is_harvester"))
        show_category(BUILDING_MENU_RAW_MATERIALS, is_harvester)
        show_category(BUILDING_MENU_INDUSTRY, is_harvester || params.flag("is_workshop"))
        show_category(BUILDING_MENU_FARMS, params.flag("is_farm"))
        show_category(BUILDING_MENU_FORTS, params.flag("is_fort"))
        show_category(BUILDING_MENU_DEFENSES, params.flag("is_defense"))
        show_category(BUILDING_MENU_SHRINES, params.flag("is_shrine"))
        show_category(BUILDING_MENU_TEMPLES, params.flag("is_temple"))
        show_category(BUILDING_MENU_TEMPLE_COMPLEX, params.flag("is_temple_complex"))
        show_category(BUILDING_MENU_CONSTURCTION_GUILDS, params.flag("is_guild"))
        show_category(BUILDING_MENU_BEAUTIFICATION, params.flag("is_beautification"))
        show_category(BUILDING_MENU_WATER_CROSSINGS, params.flag("is_water_crossing"))
        show_category(BUILDING_MENU_MONUMENTS, params.flag("is_monument"))
        show_category(BUILDING_MENU_EDUCATION, params.flag("is_education"))
    }
}

building_menu_ctrl.count_items = function(submenu) {
    var cached = building_menu_ctrl.count_cache[submenu]
    if (cached !== undefined && cached !== null) {
        return cached
    }

    for (var i = 0; i < building_menu.length; i++) {
        if (building_menu[i].id != submenu) continue
        var group = building_menu[i]
        var count = 0
        for (var j = 0; j < group.items.length; j++) {
            var item_type = group.items[j]
            if (building_menu_ctrl.is_submenu(item_type)) {
                count += (building_menu_ctrl.count_items(item_type) > 0) ? 1 : 0
            } else {
                count += building_menu_ctrl.is_enabled(item_type) ? 1 : 0
            }
        }
        building_menu_ctrl.count_cache[submenu] = count
        return count
    }
    building_menu_ctrl.count_cache[submenu] = 0
    return 0
}

building_menu_ctrl.next_index = function(submenu, current) {
    for (var i = 0; i < building_menu.length; i++) {
        if (building_menu[i].id != submenu) continue
        var group = building_menu[i]
        for (var j = current + 1; j < group.items.length; j++) {
            var item_type = group.items[j]
            if (!building_menu_ctrl.is_enabled(item_type)) continue
            if (building_menu_ctrl.is_submenu(item_type) && building_menu_ctrl.count_items(item_type) == 0) continue
            return j
        }
        return 0
    }
    return 0
}

building_menu_ctrl.item_type = function(submenu, index) {
    for (var i = 0; i < building_menu.length; i++) {
        if (building_menu[i].id != submenu) continue
        var group = building_menu[i]
        return (index >= 0 && index < group.items.length) ? group.items[index] : 0
    }
    return 0
}

building_menu_ctrl.update_resource_buildings = function() {
    var disable_if = function(type, resource) {
        if (!__city_can_produce_resource(resource)) {
            building_menu_ctrl.use_building(type, false)
        }
    }
    var use_if_produce = function(type, resource) {
        building_menu_ctrl.use_building(type, __city_can_produce_resource(resource))
    }
    use_if_produce(BUILDING_BARLEY_FARM, RESOURCE_BARLEY)
    use_if_produce(BUILDING_FLAX_FARM, RESOURCE_FLAX)
    use_if_produce(BUILDING_GRAIN_FARM, RESOURCE_GRAIN)
    use_if_produce(BUILDING_LETTUCE_FARM, RESOURCE_LETTUCE)
    use_if_produce(BUILDING_POMEGRANATES_FARM, RESOURCE_POMEGRANATES)
    use_if_produce(BUILDING_CHICKPEAS_FARM, RESOURCE_CHICKPEAS)
    use_if_produce(BUILDING_FIGS_FARM, RESOURCE_FIGS)
    use_if_produce(BUILDING_HENNA_FARM, RESOURCE_HENNA)
    use_if_produce(BUILDING_HUNTING_LODGE, RESOURCE_GAMEMEAT)
    use_if_produce(BUILDING_CATTLE_RANCH, RESOURCE_MEAT)
    disable_if(BUILDING_FISHING_WHARF, RESOURCE_FISH)
    disable_if(BUILDING_CLAY_PIT, RESOURCE_CLAY)
    disable_if(BUILDING_WOOD_CUTTERS, RESOURCE_TIMBER)
    disable_if(BUILDING_REED_GATHERER, RESOURCE_REEDS)
    disable_if(BUILDING_STONE_QUARRY, RESOURCE_STONE)
    disable_if(BUILDING_LIMESTONE_QUARRY, RESOURCE_LIMESTONE)
    disable_if(BUILDING_GRANITE_QUARRY, RESOURCE_GRANITE)
    disable_if(BUILDING_SANDSTONE_QUARRY, RESOURCE_SANDSTONE)
    disable_if(BUILDING_COPPER_MINE, RESOURCE_COPPER)
    disable_if(BUILDING_GEMSTONE_MINE, RESOURCE_GEMS)

    var henna_can_be_had = __city_can_produce_resource(RESOURCE_HENNA) || __city_resource_can_import(RESOURCE_HENNA, false)
    if (!henna_can_be_had && !__city_can_produce_resource(RESOURCE_PAINT)) {
        building_menu_ctrl.use_building(BUILDING_PAINT_WORKSHOP, false)
    }
}

building_menu_ctrl.enable_correct_palace_tier = function() {
    var rank = scenario.player_rank
    if (rank < 6) {
        building_menu_ctrl.use_building(BUILDING_TOWN_PALACE, false)
        building_menu_ctrl.use_building(BUILDING_CITY_PALACE, false)
        building_menu_ctrl.use_building(BUILDING_FAMILY_MANSION, false)
        building_menu_ctrl.use_building(BUILDING_DYNASTY_MANSION, false)
    } else if (rank < 8) {
        building_menu_ctrl.use_building(BUILDING_VILLAGE_PALACE, false)
        building_menu_ctrl.use_building(BUILDING_CITY_PALACE, false)
        building_menu_ctrl.use_building(BUILDING_PERSONAL_MANSION, false)
        building_menu_ctrl.use_building(BUILDING_DYNASTY_MANSION, false)
    } else {
        building_menu_ctrl.use_building(BUILDING_VILLAGE_PALACE, false)
        building_menu_ctrl.use_building(BUILDING_TOWN_PALACE, false)
        building_menu_ctrl.use_building(BUILDING_PERSONAL_MANSION, false)
        building_menu_ctrl.use_building(BUILDING_FAMILY_MANSION, false)
    }
}

building_menu_ctrl.update_temple_complexes = function() {
    if (game_features.gameplay_change_multiple_temple_complexes) {
        return
    }

    var complex_id = __city_temple_complex_id(0)
    var complex = complex_id ? new BuildingTempleComplex(complex_id) : null
    var types_count = __city_temple_complex_types_count()

    if (complex) {
        for (var i = 0; i < types_count; i++) {
            building_menu_ctrl.set_visible(__city_temple_complex_type_at(i), false)
        }

        var has_altar = complex.has_upgrade(1)
        var altar_count = complex.allowed_altar_count()
        for (var i = 0; i < altar_count; i++) {
            building_menu_ctrl.set_visible(complex.allowed_altar_at(i), !has_altar)
        }

        var has_oracle = complex.has_upgrade(2)
        var oracle_count = complex.allowed_oracle_count()
        for (var i = 0; i < oracle_count; i++) {
            building_menu_ctrl.set_visible(complex.allowed_oracle_at(i), !has_oracle)
        }

        if (has_altar && has_oracle) {
            building_menu_ctrl.use_building(BUILDING_MENU_TEMPLE_COMPLEX, false)
        }
    } else {
        for (var i = 0; i < types_count; i++) {
            building_menu_ctrl.set_visible(__city_temple_complex_type_at(i), true)
        }

        for (var t = 0; t < BUILDING_MAX; t++) {
            var params = city.get_building_params_by_type(t)
            if (params.need("altar") || params.need("oracle")) {
                building_menu_ctrl.set_visible(t, false)
            }
        }
    }
}

building_menu_ctrl.update_gods_available = function(god, available) {
    var god_buildings = [
        [BUILDING_TEMPLE_OSIRIS, BUILDING_SHRINE_OSIRIS],
        [BUILDING_TEMPLE_RA,     BUILDING_SHRINE_RA],
        [BUILDING_TEMPLE_PTAH,   BUILDING_SHRINE_PTAH],
        [BUILDING_TEMPLE_SETH,   BUILDING_SHRINE_SETH],
        [BUILDING_TEMPLE_BAST,   BUILDING_SHRINE_BAST],
    ]
    if (god >= 0 && god < god_buildings.length) {
        var buildings = god_buildings[god]
        for (var i = 0; i < buildings.length; i++) {
            building_menu_ctrl.use_building(buildings[i], available)
        }
    }
}

// Enhanced buildings not listed in campaign `buildings[]`: unlock when their flag is ON.
building_menu_ctrl.apply_enhanced_buildings = function() {
    building_menu_ctrl.use_building(BUILDING_DIKE, !!game_features.gameplay_enhanced_flood_basins)
    building_menu_ctrl.use_building(BUILDING_FOOD_MILL, !!game_features.gameplay_enhanced_food_mill)
    building_menu_ctrl.use_building(BUILDING_INDUSTRY_OFFICE, !!game_features.gameplay_enhanced_industry_office)
}

building_menu_ctrl.update = function(stage) {
    if (stage == "disable_all") {
        building_menu_ctrl.set_all(false, true)
    } else if (stage == "stage_normal") {
        // Menu flags only — allowed_buildings stay from mission config.
        building_menu_ctrl.set_all(false, false)
        for (var i = 0; i < BUILDING_MAX; i++) {
            if (__scenario_building_allowed(i)) {
                building_menu_ctrl.use_building(i, true)
            }
        }
        building_menu_ctrl.update_resource_buildings()
        building_menu_ctrl.enable_correct_palace_tier()
        building_menu_ctrl.update_temple_complexes()
    } else if (stage == "enable_all") {
        // Menu + scenario allow: planner gates ghost on scenario_data_t::building_allowed.
        building_menu_ctrl.set_all(true, true)
    } else if (stage == "apply_enhanced") {
        building_menu_ctrl.apply_enhanced_buildings()
        emit event_building_menu_changed{ temp: true }
        return
    }

    for (var i = 0; i < building_menu.length; i++) {
        if (building_menu[i].id == BUILDING_MENU_DEFAULT) {
            var group = building_menu[i]
            for (var j = 0; j < group.items.length; j++) {
                building_menu_ctrl.use_building(group.items[j], true)
            }
            break
        }
    }

    if (stage != "disable_all") {
        building_menu_ctrl.apply_enhanced_buildings()
    }

    emit event_building_menu_changed{ temp: true }
}

[es=event_building_menu_update]
function building_menu_ctrl_on_update(ev) {
    building_menu_ctrl.update(ev.stage)
}

[es=event_religion_god_status_update]
function building_menu_ctrl_on_god_status(ev) {
    building_menu_ctrl.update_gods_available(ev.god, ev.status != 0)
}

[es=event_use_building]
function building_menu_ctrl_on_use_building(ev) {
    building_menu_ctrl.use_building(ev.type, ev.en)
}
