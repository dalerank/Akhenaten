module city_panels

require engine_natives
require game/script_events
require game/debug/text_filter
require game/city/build_menu

let CONFIG_PREFIXES = fixed_array("building_", "build_planner_")
let HIDDEN_BUILDINGS = fixed_array(
    BuildingType.clear_land,
    BuildingType.road,
    BuildingType.small_mastaba_side,
    BuildingType.small_mastaba_wall,
    BuildingType.small_mastaba_entrance,
    BuildingType.medium_mastaba_side,
    BuildingType.medium_mastaba_wall,
    BuildingType.medium_mastaba_entrance,
    BuildingType.large_mastaba_side,
    BuildingType.large_mastaba_wall,
    BuildingType.large_mastaba_entrance
)

function migration_panel() {
    if (!imgui_tree_node("Migration")) {
        return
    }
    var migration & = unsafe(city_migration())
    imgui_begin_table("Migration")
    edit_row("invading_cap", migration.invading_cap)
    edit_row("migration_cap", migration.migration_cap)
    edit_row("percentage_by_sentiment", migration.percentage_by_sentiment)
    edit_row("percentage_by_unemployments", migration.percentage_by_unemployments)
    edit_row("emigration_message_shown", migration.emigration_message_shown)
    edit_row("newcomers", migration.newcomers)
    edit_row("percentage", migration.percentage)
    edit_row("refused_immigrants_today", migration.refused_immigrants_today)
    edit_row("emigrated_today", migration.emigrated_today)
    edit_row("immigrated_today", migration.immigrated_today)
    edit_row("emigration_queue_size", migration.emigration_queue_size)
    edit_row("immigration_queue_size", migration.immigration_queue_size)
    edit_row("immigration_duration", migration.immigration_duration)
    edit_row("emigration_amount_per_batch", migration.emigration_amount_per_batch)
    edit_row("emigration_duration", migration.emigration_duration)
    edit_row("immigration_amount_per_batch", migration.immigration_amount_per_batch)
    edit_row("nobles_leave_city_this_year", migration.nobles_leave_city_this_year)
    imgui_end_table()
    imgui_tree_pop()
}

function sentiment_panel() {
    if (!imgui_tree_node("Sentiment")) {
        return
    }
    var mood & = unsafe(city_sentiment())
    imgui_begin_table("Sentiment")
    edit_row("value:", mood.value)
    edit_row("previous_value:", mood.previous_value)
    edit_row("message_delay:", mood.message_delay)
    edit_row("include_tents:", mood.include_huts)
    edit_row("unemployment_pct:", mood.unemployment_pct)
    edit_row("wages:", mood.wages)
    edit_row("low_mood_cause:", mood.low_mood_cause)
    edit_row("protesters:", mood.protesters)
    edit_row("criminals:", mood.criminals)
    edit_row("can_create_mugger:", mood.can_create_mugger)
    edit_row("can_create_protestor:", mood.can_create_protestor)
    edit_row("last_mugger_message:", mood.last_mugger_message)
    edit_row("contribution_taxes:", mood.contribution_taxes)
    edit_row("contribution_wages:", mood.contribution_wages)
    edit_row("contribution_employment:", mood.contribution_employment)
    edit_row("penalty_huts:", mood.contribution_penalty_huts)
    edit_row("monuments:", mood.contribution_monuments)
    edit_row("religion_coverage:", mood.contribution_religion_coverage)
    imgui_end_table()
    imgui_tree_pop()
}

function enemy_armies_panel() {
    if (!imgui_tree_node("Enemy Armies")) {
        return
    }
    for (i in range(enemy_armies_max())) {
        if (int(enemy_army_at(i).formation_id) != 0) {
            enemy_army_rows(i)
        }
    }
    imgui_tree_pop()
}

function enemy_army_rows(index : int) {
    var army & = unsafe(enemy_army_at(index))
    if (!imgui_tree_node("enemy_army_{index}", "Army #{int(army.army_id)} (invasion_id: {index})")) {
        return
    }
    imgui_begin_table("EnemyArmy{index}")
    edit_row("army_id", army.army_id)
    edit_row("formation_id", army.formation_id)
    edit_row("layout", army.layout)
    show_row("home", int2(army.home.x, army.home.y))
    show_row("destination", int2(army.destination.x, army.destination.y))
    edit_row("destination_building_id", army.destination_building_id)
    edit_row("num_batalions", army.num_batalions)
    var number = 0
    army.each_battalion($(id : int) {
        show_row("battalion {number}", id)
        number++
    })
    edit_row("ignore_pharaoh_soldiers", army.ignore_pharaoh_soldiers)
    edit_row("buildings_to_destroy", army.buildings_to_destroy)
    edit_row("buildings_destroyed", army.buildings_destroyed)
    imgui_end_table()
    imgui_tree_pop()
}

function building_label(building : int) : string {
    let name = building_static_config_name(building)
    if (empty(name)) {
        return "type_{building}"
    }
    for (prefix in CONFIG_PREFIXES) {
        if (name.starts_with(prefix)) {
            return slice(name, length(prefix))
        }
    }
    return name
}

function buildings_panel() {
    if (!imgui_tree_node("City Buildings")) {
        return
    }
    var valid = 0
    for (id in range(1, MAX_BUILDINGS)) {
        valid += building_is_valid(id) ? 1 : 0
    }
    let slots = MAX_BUILDINGS - 1
    imgui_begin_table("CityBuildings")
    show_row("total_slots", slots)
    show_row("valid_buildings", valid)
    show_row("invalid_slots", slots - valid)
    imgui_end_table()
    if (imgui_tree_node("Building Counts")) {
        building_count_rows()
        imgui_tree_pop()
    }
    imgui_tree_pop()
}

function building_count_rows() {
    var counts : array<int>
    var types : array<int>
    counts.resize(int(BuildingType.max))
    for (id in range(1, MAX_BUILDINGS)) {
        let building = building_is_valid(id) ? building_type(id) : 0
        if (building > 0 && building < length(counts)) {
            if (counts[building] == 0) {
                types.push(building)
            }
            counts[building]++
        }
    }
    imgui_begin_table("CityBuildingCounts")
    for (building in types) {
        show_row(building_label(building), counts[building])
    }
    imgui_end_table()
}

function listed(types : BuildingType[]; building : int) : bool {
    for (kind in types) {
        if (int(kind) == building) {
            return true
        }
    }
    return false
}

function filtered_buildings(filter : TextFilter) : array<int> {
    var shown : array<int>
    for (building in range(1, int(BuildingType.max))) {
        if (building_has_das_config(building) && !listed(HIDDEN_BUILDINGS, building)
            && filter.matches(building_label(building))) {
            shown.push(building)
        }
    }
    return <- shown
}

function allowed_buildings_panel() {
    var filter = text_filter("##allowed_buildings_filter")
    let count = length(filtered_buildings(filter))
    if (!imgui_tree_node("AllowedBuildings", "Allowed Buildings ({count})")) {
        return
    }
    filter.draw()
    let shown <- filtered_buildings(filter)
    imgui_begin_table("AllowedBuildingsTable")
    for (building in shown) {
        let allowed = scenario_building_allowed(building)
        let next = check_row(building_label(building), allowed)
        if (next != allowed) {
            emit(event_use_building(kind = as_building(building), en = next))
        }
    }
    imgui_end_table()
    imgui_tree_pop()
}
