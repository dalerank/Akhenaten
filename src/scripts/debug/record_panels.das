module record_panels

require engine_natives
require game/windows/window_base

let SECTIONS = 3

function figure_panel() {
    if (!imgui_tree_node("Figure")) {
        return
    }
    let id = debug_figure()
    if (id > 0) {
        imgui_begin_table("split")
        imgui_tree_row(id * SECTIONS, "Common", true) $() {
            figure_rows(id)
            figure_kind_rows(id)
        }
        imgui_tree_row(id * SECTIONS + 1, "Anim", true) $() {
            var figure & = unsafe(figure_fields(id))
            anim_rows(figure.animctx)
        }
        imgui_tree_row(id * SECTIONS + 2, "Formation", true) $() {
            let figure & = unsafe(figure_fields(id))
            show_row("formation_id", figure.formation_id)
            show_row("index_in_formation", figure.index_in_formation)
            show_row("formation_at_rest", figure.formation_at_rest)
        }
        imgui_end_table()
    } else {
        imgui_text("No selected figure")
    }
    imgui_tree_pop()
}

function name_row(title, name : string) {
    show_row(title, empty(name) ? "none" : name)
}

function figure_rows(id : int) {
    var figure & = unsafe(figure_fields(id))
    if (button_row("Kill")) {
        get_figure(id).poof()
    }
    show_row("id", figure.id)
    show_row("resource_id", "{as_resource(int(figure.resource_id))}")
    edit_row("resource_amount_full", figure.resource_amount_full)
    edit_row("home_building_id", figure.home_building_id)
    edit_row("destination_building_id", figure.destination_building_id)
    edit_row("action_state", figure.action_state)
    show_row("type(name)", figure.config_name)
    show_row("type", uint16(int(figure.kind)))
    edit_row("wait_ticks", figure.wait_ticks)
    name_row("terrain_type", terrain_names(int(figure.terrain_type)))
    edit_row("roam_length", figure.roam_length)
    edit_row("main_image_id", figure.main_image_id)
    edit_row("cart_image_id", figure.cart_image_id)
    edit_row("use_cross_country", figure.use_cross_country)
    show_row("state", figure.state)
    edit_row("faction_id", figure.faction_id)
    edit_row("action_state_before_attack", figure.action_state_before_attack)
    edit_row("direction", figure.direction)
    edit_row("previous_tile_direction", figure.previous_tile_direction)
    edit_row("attack_direction", figure.attack_direction)
    edit_row("tile", figure.tile)
    show_row("grid_offset", figure.tile.grid_offset)
    edit_row("previous_tile", figure.previous_tile)
    edit_row("source_tile", figure.source_tile)
    edit_row("destination_tile", figure.destination_tile)
    edit_row("missile_damage", figure.missile_damage)
    edit_row("damage", figure.damage)
    edit_row("wait_ticks", figure.wait_ticks)
    edit_row("action_state", figure.action_state)
    edit_row("progress_inside_speed", figure.progress_inside_speed)
    edit_row("progress_inside", figure.progress_inside)
    edit_row("progress_on_tile", figure.progress_on_tile)
    edit_row("routing_path_id", figure.routing_path_id)
    edit_row("routing_path_current_tile", figure.routing_path_current_tile)
    edit_row("routing_path_length", figure.routing_path_length)
    edit_row("in_building_wait_ticks", figure.in_building_wait_ticks)
    edit_row("outside_road_ticks", figure.outside_road_ticks)
    edit_row("max_roam_length", figure.max_roam_length)
    edit_row("roam_wander_freely", figure.roam_wander_freely)
    edit_row("roam_random_counter", figure.roam_random_counter)
    edit_row("roam_turn_direction", figure.roam_turn_direction)
    edit_row("roam_ticks_until_next_turn", figure.roam_ticks_until_next_turn)
    edit_row("cc_coords", figure.cc_coords)
    edit_row("cc_destination", figure.cc_destination)
    edit_row("cc_delta", figure.cc_delta)
    edit_row("cc_delta_xy", figure.cc_delta_xy)
    edit_row("cc_direction", figure.cc_direction)
    edit_row("speed_multiplier", figure.speed_multiplier)
    edit_row("min_max_seen", figure.min_max_seen)
    edit_row("movement_ticks_watchdog", figure.movement_ticks_watchdog)
    edit_row("leading_figure_id", figure.leading_figure_id)
    edit_row("cart_offset", figure.cart_offset)
    name_row("name", figure.name_text)
    edit_row("terrain_usage", figure.terrain_usage)
    edit_row("allow_move_type", figure.allow_move_type)
    edit_row("height_adjusted_ticks", figure.height_adjusted_ticks)
    edit_row("current_height", figure.current_height)
    edit_row("target_height", figure.target_height)
    edit_row("collecting_item_id", figure.collecting_item_id)
    show_row("phrase_key", figure.phrase_key)
    show_row("phrase_sound", figure.phrase_sound)
    edit_row("main_cached_pos", main_cached_pos(id))
    edit_row("cart_cached_pos", cart_cached_pos(id))
}

function figure_kind_rows(id : int) {
    var figure & = unsafe(figure_fields(id))
    if (figure.kind == FigureType.none) {
        return
    }
    var caravan = trade_caravan_fields(get_figure(id))
    var ship = trade_ship_data(get_figure(id))
    if (figure.kind == FigureType.emigrant) {
        show_row("migrant_num_people", figure.runtime_byte)
    } elif (figure.kind == FigureType.immigrant) {
        edit_row("immigrant_home_building_id", figure.home_building_id)
    } elif (caravan != null) {
        edit_row("trader_id", caravan.trader_id)
        edit_row("empire_city_id", caravan.empire_city_id)
    } elif (ship != null) {
        edit_row("trader_id", ship.trader_id)
        edit_row("empire_city_id", ship.empire_city_id)
        edit_row("trade_ship_failed_dock_attempts", ship.failed_dock_attempts)
        edit_row("ship_dock_index", ship.ship_dock_index)
        edit_row("trader_amount_bought", ship.amount_bought)
    } elif (figure.kind == FigureType.native_trader) {
        show_row("trader_id", 0)
    }
}

function building_panel() {
    if (!imgui_tree_node("Building")) {
        return
    }
    let id = debug_building()
    if (id > 0) {
        imgui_begin_table("split")
        imgui_tree_row(id * SECTIONS, "Building", false) $() {
            building_rows(id)
        }
        imgui_tree_row(id * SECTIONS + 1, "Anim", false) $() {
            var building & = unsafe(building_fields(id))
            anim_rows(building.anim)
        }
        imgui_tree_row(id * SECTIONS + 2, "Runtime", false) $() {
            industry_rows(id)
        }
        imgui_end_table()
    }
    imgui_tree_pop()
}

function building_rows(id : int) {
    var building & = unsafe(building_fields(id))
    if (button_row("Untype/Destroy")) {
        get_building(id).collapse()
    }
    show_row("id", building.id)
    show_row("state", building.state_name)
    edit_row("size", building.size)
    edit_row("tile", building.tile)
    show_row("type", "{building.type_name} [{int(building.kind)}]")
    edit_row("road_network_id", building.road_network_id)
    edit_row("percentage_houses_covered", building.percentage_houses_covered)
    edit_row("distance_from_entry", building.distance_from_entry)
    edit_row("road_access", building.road_access)
    edit_row("figure_spawn_delay", building.figure_spawn_delay)
    edit_row("figure_roam_direction", building.figure_roam_direction)
    edit_row("has_water_access", building.has_water_access)
    edit_row("has_open_water_access", building.has_open_water_access)
    edit_row("prev_part_building_id", building.prev_part_building_id)
    edit_row("next_part_building_id", building.next_part_building_id)
    show_row("stored_amount_first", building.stored_amount_first)
    show_row("stored_amount_second", building.stored_amount_second)
    edit_row("num_workers", building.num_workers)
    show_row("labor_category", building.labor_category)
    show_row("output.resource_first_id", building.output_first)
    show_row("output.resource_second_id", building.output_second)
    edit_row("output_resource_second_rate", building.output_resource_second_rate)
    edit_row("has_road_access", building.has_road_access)
    edit_row("disease_days", building.disease_days)
    edit_row("common_health", building.common_health)
    edit_row("malaria_risk", building.malaria_risk)
    edit_row("collapse_risk", building.collapse_risk)
    edit_row("structure_damage", building.structure_damage)
    edit_row("fire_risk", building.fire_risk)
    edit_row("fire_duration", building.fire_duration)
    edit_row("health_proof", building.health_proof)
    edit_row("fire_proof", building.fire_proof)
    edit_row("damage_proof", building.damage_proof)
    edit_row("formation_id", building.formation_id)
    edit_row("has_plague", building.has_plague)
    edit_row("desirability", building.current_desirability)
    edit_row("is_adjacent_to_water", building.is_adjacent_to_water)
    edit_row("storage_id", building.storage_id)
    edit_row("show_on_problem_overlay", building.show_on_problem_overlay)
    edit_row("deben_storage", building.deben_storage)
    edit_row("tax_income_or_storage", building.tax_income_or_storage)
}

function industry_rows(id : int) {
    var building & = unsafe(building_fields(id))
    var industry = industry_fields(get_building(id))
    if (industry == null) {
        return
    }
    edit_row("progress", building.progress)
    edit_row("progress_max", building.progress_max)
    edit_row("spawned_worker_this_month", industry.spawned_worker_this_month)
    edit_row("max_gatheres", industry.max_gatheres)
    edit_row("produce_multiplier", industry.produce_multiplier)
    show_row("processed_figure", industry.processed_figure)
}

function anim_rows(var anim : AnimContext) {
    show_row("key", anim.key)
    edit_row("base", anim.base)
    edit_row("offset", anim.offset)
    edit_row("hashtime", anim.hashtime)
    edit_row("pos", anim.pos)
    edit_row("frame_duration", anim.frame_duration)
    edit_row("max_frames", anim.max_frames)
    edit_row("frame", anim.frame)
    edit_row("can_reverse", anim.can_reverse)
    edit_row("loop", anim.loop)
    edit_row("is_reverse", anim.is_reverse)
    edit_row("was_finished", anim.was_finished)
}
