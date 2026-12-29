require tests/military

// OG FIG_BALLISTA: the ballista of a tower needs the tower's sentry and workers, and shoots javelins, not bolts.

let BALLISTA = FigureType.ballista
let SENTRY = FigureType.tower_sentry
let AIM_TICKS = 10

enum BallistaAction {
    looking = 180
    firing = 181
}

function create_ballista(tower : int) : int {
    city_remove_figures(int(BALLISTA))
    let id = post_to_tower(BALLISTA, tower, BuildingSlot.ballista, map_center())
    test_figure_set_action(id, int(BallistaAction.looking))
    return id
}

[export]
function run_test() {
    check_equal(test_figure_type_category(BALLISTA), int(FigureCategory.inactive), "the category of a ballista")
    check_equal(test_figure_type_missile_attack(BALLISTA), 100, "the missile attack")
    check_equal(test_figure_type_missile_delay(BALLISTA), 100, "the missile delay")
    check_equal(test_figure_type_missile_range(BALLISTA), 15, "the missile range")

    test_reload_city_session()
    let tower = create_tower(map_center())
    post_to_tower(SENTRY, tower, BuildingSlot.service, map_center())
    let ready = create_ballista(tower)
    test_figure_action_perform(ready)
    check(is_alive(ready), "a ballista with a sentry and workers stays")
    check_equal(test_figure_get_action(ready), int(BallistaAction.looking), "the action of a new ballista")

    test_building_set_figure_slot(tower, int(BuildingSlot.service), 0)
    let unguarded = create_ballista(tower)
    test_figure_action_perform(unguarded)
    check(!is_alive(unguarded), "a ballista without a sentry disappears")

    post_to_tower(SENTRY, tower, BuildingSlot.service, map_center())
    test_building_set_workers(tower, 0)
    let unmanned = create_ballista(tower)
    test_figure_action_perform(unmanned)
    check(!is_alive(unmanned), "a ballista without workers disappears")

    test_building_set_workers(tower, TOWER_WORKERS)
    let shooter = create_ballista(tower)
    create_figure(FigureType.enemy_egyptian_spear, map_center() + int2(3, 0))
    test_figure_set_action(shooter, int(BallistaAction.firing))
    test_figure_set_wait_ticks_missile(shooter, test_figure_type_missile_delay(BALLISTA))
    test_figure_set_wait_ticks(shooter, AIM_TICKS - 1)
    let javelins = test_count_figures(FigureType.javelin)
    let bolts = test_count_figures(FigureType.bolt)
    test_figure_action_perform(shooter)
    check_equal(test_count_figures(FigureType.javelin), javelins + 1, "javelins after the shot")
    check_equal(test_count_figures(FigureType.bolt), bolts, "bolts after the shot")
}
