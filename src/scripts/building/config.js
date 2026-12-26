log_info("akhenaten: building info started")

function get_building_config(name) {
    return __js_global(name)
}

function get_building_config_by_id(type) {
    return get_building_config(__building_static_config_name(type))
}

function building_is_unique_built(type) {
    if (!city.get_building_params_by_type(type).unique_building) return false
    if (type == BUILDING_PERSONAL_MANSION || type == BUILDING_FAMILY_MANSION || type == BUILDING_DYNASTY_MANSION) {
        return __city_get_mansion_id() > 0
    }
    if (type == BUILDING_VILLAGE_PALACE || type == BUILDING_TOWN_PALACE || type == BUILDING_CITY_PALACE
        || type == BUILDING_VILLAGE_PALACE_UP || type == BUILDING_TOWN_PALACE_UP) {
        return __city_get_palace_id() > 0
    }
    if (type == BUILDING_MILITARY_ACADEMY || type == BUILDING_MILITARY_ACADEMY_2 || type == BUILDING_MILITARY_ACADEMY_3) {
        return __city_count_total_buildings(BUILDING_MILITARY_ACADEMY) > 0
            || __city_count_total_buildings(BUILDING_MILITARY_ACADEMY_2) > 0
            || __city_count_total_buildings(BUILDING_MILITARY_ACADEMY_3) > 0
    }
    return __city_count_total_buildings(type) > 0
}
