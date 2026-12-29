require tests/military

// OG figure_enemy_chariot: it pulls a cart, the Egyptian one is twice as fast, and it drowns on a flooded plain. Without
// Pharaoh data neither the chariot nor its cart has an image, so the image of the cart is checked only next to the other.

let CHARIOT = FigureType.enemy_assyrian_chariot

[export]
function run_test() {
    test_reload_city_session()
    check_enemy_class(CHARIOT)
    check_enemy_class(FigureType.enemy_egyptian_chariot)
    let chariot = create_figure(CHARIOT, map_center())
    test_figure_set_action(chariot, int(ActionEnemyFastSword.initial))
    test_figure_set_wait_ticks(chariot, 1)
    test_figure_action_perform(chariot)
    check(test_enemy_chariot_refresh_cart(chariot) != 0, "the chariot pulls a cart")
    check(test_figure_main_image_id(chariot) <= 0 || test_figure_cart_image_id(chariot) > 0, "the cart has an image")

    let egyptian = create_figure(FigureType.enemy_egyptian_chariot, map_center() + int2(2, 0))
    check_equal(test_enemy_speed_multiplier(egyptian), 2, "the speed of the Egyptian chariot")
    city_remove_figures(int(CHARIOT))
    check(!is_alive(create_on_flooded_ground(CHARIOT)), "the chariot drowns")
}
