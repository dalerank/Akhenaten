module law shared public

require tests/military public

let WALK_TICKS = 640
let CRUDE_HUT_CRIME = fixed_array(1, 22, 25, 35, 35)

enum LawAction {
    created = 70
    entering = 71
    roaming = 72
    returning = 73
    going_for_weapons = 74
    chasing = 76
}

struct LawPost {
    building : int
    walker : FigureType
    tile : int2
}

function start_law_post(kind : BuildingType; walker : FigureType; workers : int) : LawPost {
    test_reload_city_session()
    test_set_treasury(100000)
    test_clear_enemy_formations()
    test_city_set_security_breach(0)
    let id = test_building_place(kind)
    check_building_placed(id, kind)
    let road = building_tile(id) + int2(0, building_static_building_size(kind))
    for (x in range(-6, 9)) {
        map_terrain_add(road + int2(x, 0), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_building_set_road_access(id, road.x, road.y)
    test_building_set_workers(id, workers)
    return LawPost(building = id, walker = walker, tile = building_tile(id))
}

function send_walker(post : LawPost) : int {
    building_at(post.building).figure_spawn_delay = 0
    test_building_spawn_figure(post.building)
    let id = test_building_figure_id(post.building, int(BuildingSlot.service))
    check(id != 0, "{post.walker} leaves the building")
    return id
}

function remove_walkers(kind : FigureType) {
    city_remove_figures(int(kind))
    test_figures_update()
}

function check_law_action(id : int; action : LawAction; what : string) {
    check_equal(figure_get_action_state(id), int(action), what)
}

function act(id, ticks : int) {
    for (_ in range(ticks)) {
        test_figure_action_perform(id)
    }
}

function is_walker(id : int; kind : FigureType) : bool {
    return figure_is_valid(id) && figure_get_type(id) == int(kind)
}

function create_crude_hut(tile : int2; people, crime : int) : int {
    let hut = create_building(BuildingType.house_crude_hut, tile)
    if (people != 0) {
        test_house_set_population(hut, people)
    }
    set_building_property(hut, "crime_risk", crime)
    return hut
}

function crime_of(house : int) : int {
    return test_building_property_int(house, "crime_risk")
}

function check_law_walk(post : LawPost) {
    remove_walkers(post.walker)
    let id = post.send_walker()
    check_law_action(id, LawAction.created, "the first action of {post.walker}")
    var returns_at = 0
    var enters = false
    var only_walks = true
    for (tick in range(1, 2001)) {
        test_figure_action_perform(id)
        if (!is_walker(id, post.walker)) {
            break
        }
        let action = figure_get_action_state(id)
        if (tick == 1) {
            check_law_action(id, LawAction.roaming, "the action of {post.walker} after a tick")
        }
        if (action == int(LawAction.returning) && returns_at == 0) {
            returns_at = tick
        }
        enters = enters || action == int(LawAction.entering)
        only_walks = only_walks && action <= int(LawAction.returning)
    }
    check_equal(returns_at, WALK_TICKS + 1, "the tick when {post.walker} turns back")
    check(only_walks, "{post.walker} has no other errand")
    check(enters, "{post.walker} enters the building")
    check(!is_walker(id, post.walker), "{post.walker} is gone")
}

function check_law_death(id : int; kind : FigureType) {
    test_figure_kill(id)
    check(!is_alive(id) && test_figure_is_dying(id) == 1, "{kind} is dying")
    test_figure_action_perform_dying(id)
    check_equal(figure_get_anim_key(id), "death", "the animation of the dying {kind}")
    for (_ in range(1000)) {
        if (is_walker(id, kind)) {
            test_figure_action_perform_dying(id)
        }
    }
    check(!is_walker(id, kind), "the corpse of {kind} disappears")
}
