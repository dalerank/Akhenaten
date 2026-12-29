require tests/military

// OG forts: the parade ground is always at +3, -1, a new legion takes the lowest free number, and neither a blocked
// parade ground nor a full number of forts lets another fort be placed.

let FORT = BuildingType.fort_charioteers

function start_city() {
    test_reload_city_session()
    test_set_treasury(100000)
    allow_building(FORT)
    allow_building(BuildingType.fort_ground)
}

function check_ground_place() : int {
    city_planner().global_rotation = 2
    let fort = place_fort(FORT)
    city_planner().global_rotation = 0
    let ground = int(building_at(fort).next_part_building_id)
    let offset = building_tile(ground) - building_tile(fort)
    check_equal(offset, int2(3, -1), "the parade ground of a rotated fort")
    return fort
}

function check_legion_numbers(forts : array<int>) {
    var numbers : table<int>
    for (fort in forts) {
        let number = int(get_formation(formation_of(fort)).batalion_id)
        check(number >= 1 && number <= length(forts) && !key_exists(numbers, number), "the legion number {number}")
        numbers.insert(number)
    }
}

[export]
function run_test() {
    check(!game_feature_default_bool("gameplay_change_fort_rotation"), "forts do not rotate by default")
    check(!game_feature_default_bool("gameplay_change_fort_refund_carry_troops"), "no refund of carried troops by default")
    set_feature("gameplay_enable_extra_forts", false)
    set_feature("gameplay_change_fort_rotation", false)

    start_city()
    var forts <- [check_ground_place()]
    while (forts[length(forts) - 1] != 0 && city().num_forts < city().max_forts) {
        forts.push(place_fort(FORT))
    }
    check_equal(length(forts), city().max_forts, "forts of the city")
    check_legion_numbers(forts)

    check_equal(test_find_buildable_tile(FORT), int2(-1), "a place for one more fort")
    let ground = test_find_buildable_tile(BuildingType.fort_ground)
    check(ground.x >= 0, "there is a clear 4x4 site")
    check_equal(test_placement(FORT, ground + int2(-3, 1)), CAN_NOT_PLACE, "one more fort")

    start_city()
    let tile = test_find_buildable_tile(FORT)
    check_equal(test_placement(FORT, tile), CAN_PLACE, "a fort on clear ground")
    map_terrain_add(tile + int2(4, 0), TERRAIN_ROAD)
    check_equal(test_placement(FORT, tile), CAN_NOT_PLACE, "a fort with a road on its parade ground")
}
