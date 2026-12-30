require tests/law

// OG Figure_model 89, walkers.c law_walker_action: a magistrate is a citizen with 10 hit points and no attack. It never
// chases enemies, not even during a security breach. An enemy can attack it: it fights with the images of its walk and dies.

let MAGISTRATE = FigureType.magistrate
let ENEMY = FigureType.enemy_egyptian_spear

function magistrate_param(name : string) : int {
    return figure_get_static_params_property_int(int(MAGISTRATE), name)
}

function check_no_chase(magistrate, enemy : int) {
    test_city_set_security_breach(10000)
    var chases = false
    for (_ in range(241)) {
        test_figure_action_perform(magistrate)
        chases = (chases || figure_get_action_state(magistrate) == int(LawAction.chasing)
            || test_figure_targeted_by(enemy) == magistrate)
    }
    check(!chases, "the magistrate does not chase the enemy")
    test_city_set_security_breach(0)
}

function check_fight(magistrate : int) {
    let tile = figure_get_tile(magistrate)
    let enemy = create_figure(ENEMY, tile)
    test_figure_combat_attack_at(enemy, tile.x, tile.y)
    check_equal(test_figure_in_attack(magistrate), 1, "the enemy attacks the magistrate")
    check_equal(test_figure_get_opponent_id(magistrate), enemy, "the opponent of the magistrate")
    act(magistrate, 1)
    check_equal(figure_get_anim_key(magistrate), "attack", "the animation of the fight")
    act(magistrate, 30)
    check_equal(test_figure_in_attack(magistrate), 1, "the magistrate stays in the fight")
}

[export]
function run_test() {
    check_equal(test_figure_type_category(MAGISTRATE), int(FigureCategory.citizen), "the category of a magistrate")
    check_equal(magistrate_param("max_damage"), 10, "the hit points of a magistrate")
    check_equal(magistrate_param("attack_value"), 0, "the attack of a magistrate")
    check_equal(magistrate_param("defense_value"), 0, "the armor of a magistrate")
    let walk = test_figure_type_anim_image(MAGISTRATE, "walk")
    check_equal(test_figure_type_anim_image(MAGISTRATE, "attack"), walk, "the images of the fight")

    let court = start_law_post(BuildingType.courthouse, MAGISTRATE, 10)
    let magistrate = court.send_walker()
    check_no_chase(magistrate, create_figure(ENEMY, court.tile + int2(8, 3)))
    check_fight(magistrate)
    check_law_death(magistrate, MAGISTRATE)
}
