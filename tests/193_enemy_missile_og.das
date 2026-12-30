require tests/military

let ARCHER = FigureType.enemy_egyptian_archer
let PLAYER = 1

[export]
function run_test() {
    var ground = start_shooting(FigureType.spear, ARCHER)
    ground.check_shot(FigureType.infantry, 20)
    ground.check_shot(FigureType.enemy_egyptian_spear, 0)
    ground.check_shot(FigureType.hyena, 0)
    ground.check_shot(FigureType.water_carrier, 0)
    ground.check_kill(FigureType.infantry, 131)
    ground.check_shot(FigureType.warship, 6)

    let ship = ground.place(FigureType.warship)
    test_figure_set_faction(ship, PLAYER)
    let spear = ground.missile_at(ship)
    test_figure_kill(ground.shooter)
    test_figure_action_perform(spear)
    check_equal(test_figure_get_damage(ship), 0, "the damage by the spear of a dead archer")
    check(!is_alive(spear), "the spear of a dead archer is gone")
}
