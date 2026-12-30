require tests/law

// OG walkers.c constable_fight_enemy, law_walker_chase: only during a security breach or an invasion a constable looks for
// enemies, on every 10th wrap of its walk cycle of 12 frames. It marks its target, fights it on contact and then goes home.

let CONSTABLE = FigureType.constable

[export]
function run_test() {
    check_equal(test_figure_type_category(CONSTABLE), int(FigureCategory.armed), "the category of a constable")
    let station = start_law_post(BuildingType.police_station, CONSTABLE, 6)
    let constable = station.send_walker()
    let enemy = create_figure(FigureType.enemy_egyptian_spear, station.tile + int2(6, 1))
    act(constable, 121)
    check_law_action(constable, LawAction.roaming, "the action without a breach")

    test_city_set_security_breach(10000)
    act(constable, 119)
    check_law_action(constable, LawAction.roaming, "the action before the 10th wrap")
    act(constable, 1)
    check_law_action(constable, LawAction.chasing, "the action on the 10th wrap")
    check_equal(figure_get_target_figure_id(constable), enemy, "the target of the constable")
    check_equal(test_figure_targeted_by(enemy), constable, "who chases the enemy")

    for (_ in range(1500)) {
        if (test_figure_in_attack(constable) == 0) {
            test_figure_action_perform(constable)
        }
    }
    check_equal(test_figure_in_attack(constable), 1, "the fight on contact")
    check_equal(test_figure_get_opponent_id(constable), enemy, "the opponent of the constable")
    check_equal(figure_get_anim_key(constable), "attack", "the animation of the fight")

    test_figure_set_damage(enemy, 49)
    for (_ in range(2000)) {
        if (figure_get_action_state(constable) != int(LawAction.returning)) {
            test_figure_action_perform(constable)
        }
    }
    check(!is_alive(enemy), "the enemy dies")
    check_law_action(constable, LawAction.returning, "the action after the fight")
    test_city_set_security_breach(0)
}
