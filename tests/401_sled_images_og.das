require tests/pyramid_crews

struct Look {
    resource : Resource
    ground : string
    ramp : string
}

let LOOKS = fixed_array(
    Look(resource = Resource.stone, ground = "stone", ramp = "stone_ramp"),
    Look(resource = Resource.limestone, ground = "limestone", ramp = "limestone_ramp"),
    Look(resource = Resource.granite, ground = "granite", ramp = "granite_ramp"),
    Look(resource = Resource.marble, ground = "marble", ramp = "marble_ramp"),
    Look(resource = Resource.sandstone, ground = "sandstone", ramp = "sandstone_ramp"),
    Look(resource = Resource.bricks, ground = "bricks", ramp = "bricks_ramp"),
    Look(resource = Resource.copper, ground = "copper", ramp = "bricks_ramp"),
    Look(resource = Resource.lamps, ground = "lamps", ramp = "bricks_ramp"),
    Look(resource = Resource.clay, ground = "bricks", ramp = "bricks_ramp"),
    Look(resource = Resource.none, ground = "bricks", ramp = "bricks_ramp")
)

function check_images(laborer, pyramid : int) {
    let sled = last_sled(laborer)
    for (look in LOOKS) {
        test_figure_set_resource(sled, look.resource)
        for (on_ramp, name in range(2), fixed_array(look.ground, look.ramp)) {
            check(test_sled_set_on_ramp(sled, on_ramp) != 0, "the sled moves")
            check_equal(string(figure_get_anim_key(sled)), name, "the sled with {look.resource}")
        }
    }
    for (position in range(1, TRAIN)) {
        let puller = pyramid_train_member(laborer, position)
        test_figure_update_animation(puller)
        check_equal(string(figure_get_anim_key(puller)), position % 2 == 1 ? "front" : "pulling", "the puller {position}")
    }
}

function check_enemies(tile : int2) {
    check_equal(test_figure_type_category(FigureType.sled), 0, "the category of a sled")
    let sled = create_figure(FigureType.sled, tile)
    let archer = create_figure(FigureType.enemy_egyptian_archer, tile + int2(1, 0))
    let target = test_enemy_missile_target(archer, 20)
    check(target != 0 && target != sled, "the archer aims at {target}, not at the sled")
    test_figure_kill(archer)

    let mummy = create_figure(FigureType.mummy, tile)
    check_equal(test_figure_combat_attack_at(mummy, tile.x, tile.y), 0, "a fight with a sled")
    create_figure(FigureType.immigrant, tile + int2(0, 1))
    check(test_figure_combat_attack_at(mummy, tile.x, tile.y + 1) != 0, "a fight with a citizen")
    test_figure_kill(mummy)
}

[export]
function run_test() {
    let pyramid = start_crew(MUDBRICK).pyramid
    let laborer = create_figure(FigureType.laborer, CREW_SITE + int2(12, 8))
    load_sled(laborer, pyramid, Resource.bricks)
    check_images(laborer, pyramid)
    check_enemies(CREW_SITE + int2(18, 8))

    let sled = last_sled(laborer)
    check(!figure_at(sled).has_portrait, "a sled has no portrait")
    figure_at(laborer).leading_figure_id := 0
    let alone = figure_at(laborer).class_name
    figure_at(laborer).leading_figure_id := sled
    let pulling = figure_at(laborer).class_name
    check_not_equal(pulling, alone, "the name of a laborer with a sled")
    check_equal(pulling, figure_at(pyramid_train_member(laborer, 1)).class_name, "the name of a laborer with a sled")
}
