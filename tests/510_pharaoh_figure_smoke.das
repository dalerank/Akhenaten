require tests/integral_test

let CREATED = 120
let ROAMING = 121

[export]
function run_test() {
    test_ensure_city_session()
    for (kind, x in fixed_array(FigureType.tomb_artisan, FigureType.mummy), fixed_array(-1, 1)) {
        check_equal(figure_get_type(create_figure(kind, map_center() + int2(x, 0))), int(kind), "the type of {kind}")
    }
    let pharaoh = create_figure(FigureType.pharaoh, map_center())
    check_equal(figure_get_type(pharaoh), int(FigureType.pharaoh), "the type of the Pharaoh")
    test_figure_set_action(pharaoh, CREATED)
    test_figure_action_perform(pharaoh)
    check_equal(figure_get_action_state(pharaoh), ROAMING, "the action of the Pharaoh")
    test_figure_update_animation(pharaoh)
    check_equal(figure_get_anim_key(pharaoh), "walk", "the animation of the Pharaoh")
}
