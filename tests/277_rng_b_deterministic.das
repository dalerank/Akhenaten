require tests/animals

struct ClimateHerd {
    climate : Climate
    animal : FigureType
    count : int
}

let HERDS = fixed_array(
    ClimateHerd(climate = Climate.central, animal = FigureType.asp, count = 6),
    ClimateHerd(climate = Climate.desert, animal = FigureType.scorpion, count = 2),
    ClimateHerd(climate = Climate.northern, animal = FigureType.lion, count = 4)
)

let SALT = 4097

function check_random_hash() {
    let hash = random_hash(1234, 56, SALT)
    check_equal(random_hash(1234, 56, SALT), hash, "the hash of the same numbers")
    check(hash >= 0, "the hash is not negative, got {hash}")

    var others = 0
    for (i in range(16)) {
        others += random_hash(1234, 56, SALT + i) != hash ? 1 : 0
    }
    check(others >= 14, "the hash depends on the salt, {others} others")

    var quarters : int[4]
    for (i in range(400)) {
        quarters[random_hash(i, 7, SALT + 1) % 4]++
    }
    for (count, i in quarters, count()) {
        check(count >= 60, "the hashes fill the quarter {i}, got {count}")
    }
}

function count_new_herd(herd : ClimateHerd) : int {
    test_set_scenario_climate(int(herd.climate))
    set_scenario_alt_predator_type(true)
    clear_herds()
    let tile = find_herd_tile(herd.animal)
    test_set_scenario_prey_point(0, tile.x, tile.y)
    test_set_scenario_herd_point(0, tile.x, tile.y)
    test_create_herds()
    return test_count_figures(herd.animal)
}

function clear_herds() {
    city_remove_animals()
    test_clear_scenario_prey_points()
    test_clear_scenario_herd_points()
}

[export]
function run_test() {
    test_reload_city_session()
    check_random_hash()
    for (herd in HERDS) {
        for (time in range(2)) {
            check_equal(count_new_herd(herd), herd.count, "the herd {time} of {herd.animal}")
        }
    }
    clear_herds()
}
