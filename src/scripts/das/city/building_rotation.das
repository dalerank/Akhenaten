module building_rotation

require engine_natives
require game/script_events

let SIDES = 4

[on_event]
function on_rotate(ev : event_rotate_building) {
    if (city_planner_auto_cycle_next_type()) {
        return
    }
    let building = city_planner().build_type
    if (building_params(building).flags.is_statue && !game_feature("gameplay_change_statue_variants")) {
        city_planner_next_building_variant()
        return
    }
    if (building_params(building).flags.allow_rotate || game_feature("gameui_rotate_manually")) {
        turn_planner()
    }
    city_planner_update_orientations()
}

[on_event]
function on_change_variant(ev : event_change_building_variant) {
    city_planner_next_building_variant()
}

function turn_planner() {
    let rotation = (city_planner().global_rotation + 1) % SIDES
    city_planner().global_rotation = rotation
    city_planner().relative_orientation = rotation
    city_planner().road_orientation = city_planner().road_orientation == 1 ? 2 : 1
}
