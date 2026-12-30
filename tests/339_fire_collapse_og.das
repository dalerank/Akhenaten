require tests/land

let HARD = 3
let HARD_FACTOR = 1.2
let LIMIT = 1000
let POST = BuildingType.apothecary

function find_seed(day : int; factor : int = 0) : int2 {
    for (i in range(1, 20000)) {
        let seed = int2(4660 + i * 7919, 17185 + i * 104729)
        test_random_set_state(seed.x, seed.y)
        test_random_generate_next()
        let rolled_day = test_random_1_3bit()
        test_random_generate_next()
        if (rolled_day == day && (factor == 0 || test_random_1_15bit() % 5 + 1 == factor)) {
            return seed
        }
    }
    panic("no seed for the day {day} and the factor {factor}")
    return int2(0)
}

function check_day_of(id : int) : int {
    let tile = building_tile(id)
    return (id + test_map_random_at(tile.x, tile.y)) & 7
}

function run_check(seed : int2) {
    test_random_set_state(seed.x, seed.y)
    test_city_check_building_destroying()
}

function set_risks(id, fire, collapse : int) {
    building_at(id).fire_risk = uint16(fire)
    building_at(id).collapse_risk = uint16(collapse)
}

function fire_after(id : int; seed : int2; before : int = 0) : int {
    set_risks(id, before, 0)
    run_check(seed)
    return int(building_at(id).fire_risk)
}

function create_post(climate : Climate) : int {
    start_city()
    test_set_scenario_climate(int(climate))
    return create_building(POST, map_center())
}

function check_fire(growth : int) {
    let post = create_post(Climate.central)
    let day = check_day_of(post)
    for (factor in fixed_array(1, 5)) {
        check_equal(fire_after(post, find_seed(day, factor)), growth * factor, "the fire risk with the factor {factor}")
    }
    check_equal(fire_after(post, find_seed((day + 1) & 7)), 0, "the fire risk on another day")
    set_risks(post, LIMIT - growth * 3, 0)
    run_check(find_seed(day, 3))
    check_not_equal(building_type(post), int(POST), "the building at the limit of the fire risk")

    let desert_post = create_post(Climate.desert)
    check_equal(fire_after(desert_post, find_seed(check_day_of(desert_post), 2)), 3 + growth * 2,
        "the fire risk in the desert")
}

function check_empty_house() {
    start_city()
    let shanty = create_building(BuildingType.house_meager_shanty, map_center())
    test_house_set_population(shanty, 0)
    check_equal(fire_after(shanty, find_seed(check_day_of(shanty)), 300), 0, "the fire risk of an empty house")
}

function create_bazaar(tile : int2; collapse : int) : int {
    let id = create_building(BuildingType.bazaar, tile)
    set_risks(id, 0, collapse)
    return id
}

function create_hut(kind : BuildingType; tile : int2) : int {
    let id = create_building(kind, tile)
    set_risks(id, 0, 500)
    return id
}

function check_damage(id, collapse : int; what : string) {
    check_equal(test_building_is_rubble(id), 0, "{what} stands")
    check_equal(int(building_at(id).collapse_risk), collapse, "the damage of {what}")
}

function check_collapse() {
    start_city()
    let growth = int(HARD_FACTOR * float(test_building_dcy(BuildingType.bazaar, "damage_risk", 0)))
    check(growth > 0, "the damage of a bazaar grows on hard")
    let center = map_center()
    let wet = center + int2(0, 4)
    let at_limit = create_bazaar(center, LIMIT - growth)
    let below = create_bazaar(center + int2(4, 0), LIMIT - 1 - growth)
    let plain = create_bazaar(center + int2(8, 0), 500)
    let flooded = create_bazaar(wet, 500)
    let part = create_bazaar(center + int2(4), LIMIT - 1)
    let crude = create_hut(BuildingType.house_crude_hut, center + int2(8, 4))
    let sturdy = create_hut(BuildingType.house_sturdy_hut, center + int2(9, 4))
    map_terrain_add(wet, TERRAIN_FLOODPLAIN)
    let own_part = building_at(part).prev_part_building_id
    building_at(part).prev_part_building_id = building_at(below).id
    run_check(int2(4951, 9320))
    building_at(part).prev_part_building_id = own_part

    check_equal(test_building_is_rubble(at_limit), 1, "the bazaar at the limit is rubble")
    check_damage(below, LIMIT - 1, "the bazaar below the limit")
    check_damage(plain, 500 + growth, "the usual bazaar")
    check_damage(flooded, 0, "the bazaar on the floodplain")
    check_damage(part, LIMIT - 1, "the second part of a building")
    check_damage(crude, 0, "the crude hut")
    check_damage(sturdy, 0, "the sturdy hut")
}

[export]
function run_test() {
    test_reload_city_session()
    let difficulty = game_difficulty()
    set_difficulty(HARD)
    check_equal(game_difficulty(), HARD, "the difficulty")
    check_fire(test_building_dcy(POST, "fire_risk", HARD))
    check_empty_house()
    check_collapse()
    set_difficulty(difficulty)
}
