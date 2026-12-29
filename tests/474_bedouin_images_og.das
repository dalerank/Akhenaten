require tests/invasions

// OG enemy_foot_action(ENEMY_FOOT_BEDOUIN): the images 590, 592 and 591 are the groups 13, 15 and 14 of SprAmbient, speed 8
// is 1, 1, 2 steps in turn, and a Bedouin whose formation is a herd dies (enemy.c:548).

let BEDOUIN = FigureType.bedouin
let STEPS = fixed_array(1, 1, 2, 1, 1, 2)

struct ActionImages {
    action : int
    key : string
    group : int
}

let IMAGES = fixed_array(
    ActionImages(action = int(ActionEnemyFastSword.marching), key = "walk", group = 13),
    ActionImages(action = int(ActionEnemyFastSword.attack), key = "attack", group = 15),
    ActionImages(action = ACTION_CORPSE, key = "death", group = 14)
)

function check_images(bedouin : int) {
    for (row in IMAGES) {
        let image = test_figure_type_anim_image(BEDOUIN, row.key)
        check_equal(image, int2(int(Pack.spr_ambient), row.group), "the images of {row.key}")
        test_figure_set_action(bedouin, row.action)
        test_figure_update_animation(bedouin)
        check_equal(test_figure_anim_key(bedouin), row.key, "the animation of the action {row.action}")
    }
}

function check_dies_in_herd() {
    start_invasion_session()
    invade_west(ForeignArmy(enemy = EnemyType.bedouin, size = 4, invasion_id = 1), 0)
    let bedouin = test_first_figure_of_type(BEDOUIN)
    let formation = test_figure_get_formation_id(bedouin)
    check(formation != 0, "the Bedouin has a formation")
    test_figure_action_perform(bedouin)
    check(is_alive(bedouin), "a Bedouin of an army lives")
    get_formation(formation).is_herd = true
    test_figure_action_perform(bedouin)
    check(!is_alive(bedouin), "a Bedouin of a herd dies")
}

[export]
function run_test() {
    test_reload_city_session()
    let bedouin = create_figure(BEDOUIN, map_center())
    for (steps, tick in STEPS, count()) {
        check_equal(test_bedouin_walk_ticks(bedouin), steps, "steps of the tick {tick}")
    }
    check_images(bedouin)
    check_dies_in_herd()
}
