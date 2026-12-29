require tests/invasions

// OG Bedouins in combat: soldiers attack them like enemy soldiers (missiles.c:272, military.c:707), another enemy never
// shoots at them (enemy.c:105), and they attack a citizen they meet (formation_orders.c:337).

let BEDOUIN = FigureType.bedouin

function create_raider(kind : FigureType; tile : int2) : int {
    let id = create_figure(kind, tile)
    test_figure_set_faction(id, 0)
    return id
}

[export]
function run_test() {
    test_reload_city_session()
    test_clear_enemy_formations()
    check_enemy_class(BEDOUIN)
    let center = map_center()
    let bedouin = create_raider(BEDOUIN, center)
    check_equal(test_figure_is_enemy(bedouin), 1, "a Bedouin is an enemy")
    check_equal(test_soldier_combat_target(center.x + 2, center.y, 8), bedouin, "the target of a soldier")
    let archer = create_raider(FigureType.enemy_barbarian_archer, center + int2(3, 0))
    check_not_equal(test_enemy_missile_target(archer, 10), bedouin, "the target of an enemy archer")

    city_remove_figures(int(FigureType.immigrant))
    let prey_tile = center + int2(0, 4)
    let prey = create_figure(FigureType.immigrant, prey_tile)
    let raider = create_raider(BEDOUIN, prey_tile)
    test_figure_combat_attack_at(raider, prey_tile.x, prey_tile.y)
    check_equal(test_figure_get_opponent_id(raider), prey, "the opponent of the Bedouin")
    check_equal(test_figure_get_opponent_id(prey), raider, "the opponent of the citizen")
}
