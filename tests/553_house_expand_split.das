require tests/land

let MEMORY = "test_553"

struct Home {
    tile : int2
    kind : BuildingType
    size : int = 1
    people : int
    food : int
    goods : int

    function text() : string {
        return "{self.tile.x},{self.tile.y}:{int(self.kind)}:{self.size}:{self.people}:{self.food}:{self.goods};"
    }
}

struct Expansion {
    from : BuildingType
    into : BuildingType
    size : int
    offset : int2
}

let EXPANSIONS = fixed_array(
    Expansion(size = 2, from = BuildingType.house_spacious_apartment, into = BuildingType.house_common_residence),
    Expansion(size = 3, offset = int2(8, 0), from = BuildingType.house_fancy_residence,
        into = BuildingType.house_common_manor),
    Expansion(size = 4, offset = int2(16, 0), from = BuildingType.house_stately_manor,
        into = BuildingType.house_modest_estate)
)

function create_home(home : Home) : int {
    let id = create_building(home.kind, home.tile)
    test_house_set_population(id, home.people)
    test_house_set_goods(id, home.food, home.goods)
    return id
}

function homes_in(low, high : int2) : string {
    return string(test_houses_in_area(low.x, low.y, high.x, high.y))
}

function check_expansion(corner : int2; step : Expansion) {
    var grown = Home(tile = corner, kind = step.into, size = step.size, people = 30, food = 10, goods = 5)
    let main = create_home(Home(tile = corner, kind = step.from, people = 30, food = 10, goods = 5))
    let last = step.size - 1
    for (tile in tile_box(corner, corner + int2(last))) {
        if (tile.x == corner.x + last || tile.y == corner.y + last) {
            create_home(Home(tile = tile, kind = BuildingType.house_spacious_apartment, people = 7, food = 3, goods = 1))
            grown.people += 7
            grown.food += 3
            grown.goods += 1
        }
    }
    check_equal(test_house_expand(main), int(step.into), "the kind of the grown house")
    check_equal(homes_in(corner - int2(1), corner + int2(step.size)), grown.text(), "the area of the grown house")
}

function check_split(corner : int2) {
    let into = BuildingType.house_spacious_apartment
    let residence = create_home(Home(tile = corner, kind = BuildingType.house_common_residence, people = 43, food = 9,
        goods = 6))
    check_equal(test_house_devolve(residence), int(into), "the kind of the split house")
    var want = Home(tile = corner, kind = into, people = 13, food = 3, goods = 3).text()
    for (offset in fixed_array(int2(1, 0), int2(0, 1), int2(1, 1))) {
        want = "{want}{Home(tile = corner + offset, kind = into, people = 10, food = 2, goods = 1).text()}"
    }
    check_equal(homes_in(corner - int2(1), corner + int2(2)), want, "the area of the split house")
}

function live_days() {
    for (day in range(1, 4)) {
        test_city_house_process_evolve_on_day(day)
    }
}

[export]
function run_test() {
    start_city(100000)
    let corner = map_center() - int2(12)
    for (step in EXPANSIONS) {
        check_expansion(corner + step.offset, step)
    }
    check_split(corner + int2(0, 8))

    let low = corner - int2(2)
    let high = corner + int2(22, 12)
    let before = homes_in(low, high)
    check(test_save_memory(MEMORY), "the city is saved")
    live_days()
    let lived = homes_in(low, high)
    check(test_load_memory(MEMORY), "the city is loaded")
    test_drop_memory_save(MEMORY)
    check_equal(homes_in(low, high), before, "the houses after a load")
    live_days()
    check_equal(homes_in(low, high), lived, "the houses three days after a load")
}
