require tests/land

let FARM = BuildingType.grain_farm

function check_cart(farm : int; slot : BuildingSlot; resource : Resource) : int {
    check_equal(building_farm_cart_resource(farm, int(slot)), int(resource), "the load of the cart {slot}")
    return building_farm_cart_amount(farm, int(slot))
}

[export]
function run_test() {
    start_city()
    let farm = place_farm(FARM, map_center(), TERRAIN_FLOODPLAIN)
    building_farm_set_progress(farm, 1000)
    test_farm_harvest_and_clear_osiris(farm)
    check(check_cart(farm, BuildingSlot.cartpusher, Resource.grain) > 0, "grain on the cart")
    check_equal(check_cart(farm, BuildingSlot.market_buyer_2, Resource.straw), 100, "straw on the second cart")

    start_city(50000)
    for (i in range(6)) {
        building_farm_set_progress(place_farm(FARM, map_center() + int2(i * 4, 0), TERRAIN_FLOODPLAIN), 2000)
    }
    let warning = farm_food_warning()
    check(warning == 1 || warning == 2, "the warning {warning} about granaries")
}
