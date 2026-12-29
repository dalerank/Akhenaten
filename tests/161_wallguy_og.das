require tests/military

// OG FIG_WALLGUY: the recruiter sends sentries to towers, never to gatehouses; a sentry on duty that its tower does not
// know or that is off the wall disappears, one on its way walks over open ground.

let SENTRY = FigureType.tower_sentry

function create_sentry(tower : int; tile : int2; action : SentryAction) : int {
    city_remove_figures(int(SENTRY))
    let id = post_to_tower(SENTRY, tower, BuildingSlot.service, tile)
    test_figure_set_action(id, int(action))
    test_figure_action_perform(id)
    return id
}

[export]
function run_test() {
    check_equal(test_figure_type_max_roam(SENTRY), 800, "the longest way of a sentry")
    check_equal(test_figure_type_category(SENTRY), int(FigureCategory.armed), "the category of a sentry")

    test_reload_city_session()
    let center = map_center()
    let recruiter = create_building(BuildingType.recruiter, center - int2(8, 0))
    let gate = create_building(BuildingType.mud_gatehouse, center + int2(8, 0))
    test_building_force_road_access(recruiter)
    test_building_force_road_access(gate)
    test_building_set_workers(gate, TOWER_WORKERS)
    request_tower_sentry()
    check(!recruit_tower_sentry(recruiter), "a gatehouse gets no sentry")

    let tower = create_tower(center)
    request_tower_sentry()
    check(recruit_tower_sentry(recruiter), "the tower gets a sentry")
    let sentry = test_first_figure_of_type(SENTRY)
    check_equal(test_figure_get_action(sentry), int(SentryAction.going_to_tower), "the action of the recruit")

    city_remove_figures(int(SENTRY))
    let stranger = create_figure(SENTRY, center)
    test_figure_set_home(stranger, tower)
    test_figure_set_action(stranger, int(SentryAction.at_rest))
    test_figure_action_perform(stranger)
    check(!is_alive(stranger), "a sentry its tower does not know disappears")
    check(is_alive(create_sentry(tower, center, SentryAction.at_rest)), "a sentry on the wall stays")
    check(!is_alive(create_sentry(tower, center + int2(2), SentryAction.at_rest)), "a sentry off the wall disappears")
    check(is_alive(create_sentry(tower, center + int2(3), SentryAction.going_to_tower)), "a sentry on its way walks on")
}
