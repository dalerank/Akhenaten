require tests/integral_test

// OG house_size.c devolve_to_smaller: a common manor (3x3) that decays becomes a fancy residence (2x2), a modest
// estate (4x4) a stately manor (3x3). The house keeps population/divisor + remainder of its people and of each good
// (divisor 6 for the manor, 8 for the estate); the freed strip of tiles becomes garden, no new houses appear.

struct Devolve {
    kind : BuildingType
    size : int
    people : int
    food : int
    good : int
    smaller : BuildingType
    divisor : int
}

function kept(amount, divisor : int) : int {
    return amount / divisor + amount % divisor
}

function check_devolve(row : Devolve; tile : int2) {
    let house = create_building(row.kind, tile)
    test_house_set_population(house, row.people)
    test_house_set_goods(house, row.food, row.good)
    check_equal(test_house_devolve(house), int(row.smaller), "{row.kind} devolves")

    let size = row.size - 1
    let people = kept(row.people, row.divisor)
    let food = kept(row.food, row.divisor)
    let good = kept(row.good, row.divisor)
    check_equal(test_houses_in_area(tile.x - 1, tile.y - 1, tile.x + row.size, tile.y + row.size),
        "{tile.x},{tile.y}:{int(row.smaller)}:{size}:{people}:{food}:{good};", "houses in the area of {row.kind}")
    for (i in range(size + 1)) {
        check(map_terrain_is(tile + int2(size, i), TERRAIN_GARDEN), "garden on the freed column, step {i}")
        check(map_terrain_is(tile + int2(i, size), TERRAIN_GARDEN), "garden on the freed row, step {i}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let tile = map_center() - int2(8)
    check_devolve(Devolve(kind = BuildingType.house_common_manor, size = 3, people = 50, food = 13, good = 7,
        smaller = BuildingType.house_fancy_residence, divisor = 6), tile)
    check_devolve(Devolve(kind = BuildingType.house_modest_estate, size = 4, people = 70, food = 17, good = 9,
        smaller = BuildingType.house_stately_manor, divisor = 8), tile + int2(8, 0))
}
