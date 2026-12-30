require tests/integral_test

function check_figure_window(site, figure, portrait : int; what : string) {
    test_figure_set_speed(figure, 0)
    test_pump_frames(3)
    with_info_window(site) {
        check(object_info_figure_count() > 0, "figures in the window of {what}")
        for (element in fixed_array("name", "typename")) {
            let text = string(test_info_ui_text(element))
            check(!empty(text), "{element} of {what}")
            check(find(text, "$\{") < 0, "{element} of {what}: {text}")
        }
        if (portrait > 0) {
            check_equal(test_info_ui_image("bigimage"), portrait, "the portrait of {what}")
        }
    }
}

[export]
function run_test() {
    test_ensure_city_session()
    let camp = create_building(BuildingType.work_camp)
    let birds = create_figure(FigureType.birds, building_tile(camp))
    check_figure_window(camp, birds, pack_image(Pack.unloaded, 25, int(FigureType.birds)), "an animal")

    let second = create_building(BuildingType.work_camp, building_tile(camp) + int2(6, 0))
    let enemy = create_figure(FigureType.enemy_egyptian_spear, building_tile(second))
    check_figure_window(second, enemy, first_image(*figure_at(enemy), "big_image"), "an enemy")
}
