module festivals shared public

require tests/integral_test public

let PRIEST = FigureType.festival_priest
let SQUARE_SIZE = 5
let NOWHERE = int2(-1)

enum PriestAction {
    created = 8
    walking = 10
    arrived = 11
}

function start_festival_city(roads : int) {
    test_reload_city_session()
    test_set_treasury(1000000)
    camera_rotate_north()
    city_remove_figures(int(PRIEST))
    for (x in range(-roads, roads + 1)) {
        map_terrain_add(map_center() + int2(x, 0), TERRAIN_ROAD)
    }
}

function place_festival_square(tile : int2) {
    for (y in range(SQUARE_SIZE)) {
        map_terrain_add(tile + int2(2, y), TERRAIN_ROAD)
    }
    check_building_placed(test_building_place(BuildingType.festival_square, tile), BuildingType.festival_square)
}

function place_home(kind : BuildingType; tile : int2) : int {
    let home = test_building_place(kind, tile)
    check_building_placed(home, kind)
    test_building_set_workers(home, 20)
    return home
}

function update_festival_city() {
    test_map_routing_update_land()
    test_city_buildings_update_tick()
}

function next_arrival(priest : int) : int2 {
    for (_ in range(20000)) {
        let action = figure_get_action_state(priest)
        test_figure_action_perform(priest)
        if (!figure_is_valid(priest)) {
            break
        }
        if (action != int(PriestAction.arrived) && figure_get_action_state(priest) == int(PriestAction.arrived)) {
            return figure_get_tile(priest)
        }
    }
    return NOWHERE
}
