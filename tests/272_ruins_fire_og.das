require tests/integral_test

let BURN_DAYS = 32
let DESERT_MASK = 3
let USUAL_MASK = 7

function start_fire(tile : int2) : int {
    let ruin = test_burning_ruin_create(tile.x, tile.y)
    check(ruin != 0, "a burning ruin at {tile}")
    let random = test_map_random_at(tile.x, tile.y)
    check_equal(test_building_fire_duration(ruin), BURN_DAYS - (random & 7), "the days of the fire at {tile}")
    check_equal(string(test_building_anim_key(ruin)), "fire{random & 3}", "the look of the fire at {tile}")
    return ruin
}

function rolls_on_update(ruin : int) : bool {
    test_random_set_state(19088743, 124076833)
    let before = test_random_iv1()
    test_burning_ruin_update(ruin)
    return test_random_iv1() != before
}

function check_burning(ruin : int) {
    let last_day = BURN_DAYS + 1
    for (day in range(last_day + 1 - test_building_fire_duration(ruin), last_day)) {
        let rolls = rolls_on_update(ruin)
        check_equal(test_building_fire_duration(ruin), last_day - day, "days left on the day {day}")
        if ((day & USUAL_MASK) == 0) {
            check(rolls, "the fire may spread on the day {day}")
        } elif ((day & DESERT_MASK) != 0) {
            check(!rolls, "no roll on the day {day}")
        }
    }
    check_equal(test_building_is_rubble(ruin), 0, "the ruin burns until its last day")
    check(!rolls_on_update(ruin), "no roll when the fire dies")
    check_equal(test_building_is_rubble(ruin), 1, "rubble after the fire")
    check(test_building_fire_duration(ruin) <= 0, "no days left after the fire")
}

function check_hut(tile : int2) {
    let hut = create_building(BuildingType.house_crude_hut, tile)
    check(test_house_change_to(hut, BuildingType.house_sturdy_hut) != 0, "a sturdy hut at {tile}")
    let look = test_map_random_at(tile.x, tile.y) & 1
    let has_art = test_house_image_id(hut) > 0
    check_equal(string(test_house_image_key(hut)), "_{(has_art ? look : 1 - look) + 1}", "the look of the hut at {tile}")
}

[export]
function run_test() {
    test_reload_city_session()
    let west = map_center() - int2(12, 0)
    for (i in range(8)) {
        check_burning(start_fire(west + int2(3 * i, 10)))
    }
    for (i in range(8)) {
        check_hut(west + int2(3 * i, -14))
    }
}
