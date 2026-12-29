require tests/integral_test

// OG architect: with gameplay_og_architect he takes a fixed amount off the collapse risk and off damaged walls, without it
// he clears the risk (remake). His post seeks labor below 101 houses, he roams 640 and leaves by entering_exiting.

let POST = BuildingType.architect_post
let ARCHITECT = FigureType.architect
let STAFF = 5
let REPAIR = 100
let COLLAPSE_RISK = 250
let WALL_DAMAGE = 180

enum ArchitectAction {
    created = 1
    entering_exiting = 2
    roaming = 3
}

function repair_at(tile : int2) {
    test_figure_provide_service(create_figure(ARCHITECT, tile))
}

function risk_after_repair(hut : int) : int {
    building_at(hut).collapse_risk = uint16(COLLAPSE_RISK)
    repair_at(building_tile(hut))
    return int(building_at(hut).collapse_risk)
}

function check_way_out(tile : int2) {
    let road = tile + int2(1, 0)
    let post = create_building(POST, tile)
    test_make_road(road.x, road.y)
    test_building_set_road_access(post, road.x, road.y)
    test_building_set_workers(post, STAFF)

    let architect = create_figure(ARCHITECT, road)
    test_figure_set_home(architect, post)
    test_building_set_figure_slot(post, int(BuildingSlot.service), architect)
    test_figure_set_action(architect, int(ArchitectAction.created))
    test_figure_action_perform(architect)
    check_not_equal(test_figure_get_action(architect), int(ArchitectAction.created), "the action after the first tick")
    for (_ in range(8)) {
        if (test_figure_get_action(architect) == int(ArchitectAction.entering_exiting)) {
            test_figure_action_perform(architect)
        }
    }
    check_equal(test_figure_get_action(architect), int(ArchitectAction.roaming), "the action on the road")
}

[export]
function run_test() {
    set_feature("gameplay_change_architect_patrol_most_damaged", false)
    set_feature("gameplay_og_architect", true)
    test_ensure_city_session()
    check_equal(int(building_params(POST).min_houses_coverage), 101, "the houses for a labor seeker")
    check_equal(building_params(POST).building_size, 1, "the size of the post")
    check_equal(test_building_dcy(POST, "laborers", 0), STAFF, "laborers")
    check_equal(test_figure_type_max_roam(ARCHITECT), 640, "the roam length")

    let center = map_center()
    let hut = create_building(BuildingType.house_crude_hut, center)
    check_equal(risk_after_repair(hut), COLLAPSE_RISK - REPAIR, "the collapse risk after a repair in OG")

    let wall = center + int2(2, 0)
    test_make_wall(wall.x, wall.y)
    test_map_building_damage_set(wall.x, wall.y, WALL_DAMAGE)
    repair_at(wall)
    check_equal(test_map_building_damage_get(wall.x, wall.y), WALL_DAMAGE - REPAIR, "the damage of the wall after a repair")

    check_way_out(center + int2(4, 0))

    set_feature("gameplay_og_architect", false)
    check_equal(risk_after_repair(hut), 0, "the collapse risk after a repair in the remake")
}
