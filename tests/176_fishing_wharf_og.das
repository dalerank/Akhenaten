require tests/ships

let WHARF = BuildingType.fishing_wharf
let REMAKE = "gameplay_change_fishing_boat_remake"
let SPAWN_BOATS = "gameplay_fishing_wharf_spawn_boats"
let CART_SLOT = int(BuildingSlot.cartpusher)

function stored_fish(wharf : int) : int {
    return building_at(wharf).stored_resource(Resource.fish)
}

function set_catch(wharf, fish, days : int) {
    city_remove_figures(int(FigureType.cart_pusher))
    test_building_set_figure_slot(wharf, CART_SLOT, 0)
    test_fishing_wharf_set_fish_caught(wharf, fish)
    building_at(wharf).figure_spawn_delay = days
}

[export]
function run_test() {
    for (feature in fixed_array(REMAKE, SPAWN_BOATS)) {
        check(!game_feature_default_bool(feature), "{feature} is off by default")
        set_feature(feature, false)
    }
    let wharf = place_wharf(WHARF, 2, 6)

    set_catch(wharf, 1, 1)
    check_equal(test_fishing_wharf_spawn_figure(wharf), 1, "OG: a cart leaves")
    check_equal(test_fishing_wharf_fish_caught(wharf), 0, "OG: the catch after the cart has left")
    check_equal(building_at(wharf).figure_spawn_delay, 0, "OG: the days after the cart has left")
    check_equal(stored_fish(wharf), 0, "OG: the fish in the wharf")
    let cart = test_building_figure_id(wharf, CART_SLOT)
    check(figure_is_valid(cart), "OG: the cart of the wharf")
    check_equal(test_figure_resource(cart), int(Resource.fish), "OG: the goods of the cart")
    check_equal(test_figure_carrying_amount(cart), 100, "OG: the fish in the cart")

    set_feature(REMAKE, true)
    set_catch(wharf, 0, 0)
    building_at(wharf).store_resource(Resource.fish, 100)
    check_equal(stored_fish(wharf), 100, "remake: the fish in the wharf")
    check_equal(test_fishing_wharf_spawn_figure(wharf), 1, "remake: a cart leaves")
    check_equal(stored_fish(wharf), 0, "remake: the fish in the wharf after the cart has left")
}
