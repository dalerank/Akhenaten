require tests/integral_test

// OG house_evolve.c: houses eat goods right after their evolve on days 0 and 7 of the month. A house bigger
// than 1x1 uses 4x the model's amounts and eats a quarter of that per call; a 1x1 house with amount 1 eats it
// only when day % 4 == 0 (of the two consumption days, day 0).

function house_with_goods(kind : BuildingType; tile : int2) : int {
    let house = create_house(kind, tile, 10)
    for (slot in range(4)) {
        test_house_set_good(house, slot, 10)
    }
    return house
}

function check_goods(house, pottery, jewelry, linen, beer : int; what : string) {
    let b = building_at(house)
    let goods = int4(b.house_good(0), b.house_good(1), b.house_good(2), b.house_good(3))
    check_equal(goods, int4(pottery, jewelry, linen, beer), "pottery, jewelry, linen, beer, {what}")
}

[export]
function run_test() {
    test_reload_city_session()
    let tile = map_center() - int2(0, 14)

    let small = house_with_goods(BuildingType.house_spacious_apartment, tile)
    test_city_house_process_evolve_on_day(3)
    check_goods(small, 10, 10, 10, 10, "day 3")
    test_city_house_process_evolve_on_day(7)
    check_goods(small, 10, 10, 10, 10, "1x1 on day 7")
    test_city_house_process_evolve_on_day(0)
    check_goods(small, 9, 10, 10, 9, "1x1 on day 0")

    let big = house_with_goods(BuildingType.house_modest_estate, tile + int2(4, 0))
    set_building_property(big, "size", 4)
    test_house_consume_goods(big, 0)
    check_goods(big, 9, 8, 9, 9, "4x4 on day 0")
    test_house_consume_goods(big, 7)
    check_goods(big, 8, 6, 8, 8, "4x4 on day 7")
}
