require tests/military

// The war elephant of Egypt: soldiers attack it, and its trampling hurts every soldier next to it until they die.

let MOST_HITS = 64

[export]
function run_test() {
    test_reload_city_session()
    check_enemy_class(FigureType.enemy_egyptian_camel)
    check_enemy_class(FigureType.enemy_egyptian_elephant)
    let elephant = create_enemy(FigureType.enemy_egyptian_elephant, map_center())
    let tile = figure_get_tile(elephant)
    let target = test_soldier_combat_target(tile.x, tile.y, 12)
    check_equal(figure_get_type(target), int(FigureType.enemy_egyptian_elephant), "the target of a soldier")

    let soldiers = fixed_array(
        create_figure(FigureType.infantry, int2(tile.x + 1, tile.y)),
        create_figure(FigureType.infantry, int2(tile.x, tile.y + 1))
    )
    let damage = fixed_array(test_figure_get_damage(soldiers[0]), test_figure_get_damage(soldiers[1]))
    check(test_elephant_trample(elephant) != 0, "the elephant tramples")
    for (soldier, before in soldiers, damage) {
        check(test_figure_get_damage(soldier) > before, "the soldier {soldier} is hurt")
    }
    for (_ in range(MOST_HITS)) {
        if (is_alive(soldiers[0])) {
            test_elephant_trample(elephant)
        }
    }
    check(!is_alive(soldiers[0]), "the trampled soldier dies")
}
