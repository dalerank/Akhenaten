require tests/invasions

// OG invasion.c: a land army comes to the point that 1, 2 or 3 random bits choose by the number of points, or the next one,
// and takes no new random number; a fleet to the next sea point; the landing point is rolled anew.

let MOST_POINTS = 8
let RANDOM = 9320

function next_random(seed : int) : int {
    var bits = seed
    for (_ in range(31)) {
        let feedback = ((bits & 16) >> 4) ^ (bits & 1)
        bits = bits >> 1 | feedback << 30
    }
    return bits
}

function expected_land_point(points : array<int>; random : int) : int {
    let mask = length(points) <= 2 ? 1 : length(points) <= 4 ? 3 : 7
    var index = random & mask
    while (find_index(points, index) < 0) {
        index = (index + 1) % MOST_POINTS
    }
    return index
}

function check_land_points(points : array<int>) {
    test_invasion_points_clear()
    for (point in points) {
        test_invasion_land_point_set(point, 10 + point, 10)
    }
    for (random in range(128)) {
        test_random_set_state(4096 + random, RANDOM)
        let before = test_rng_short()
        let want = expected_land_point(points, random)
        check_equal(test_invasion_land_point_index(), want, "the point of {points} for the number {random}")
        check_equal(test_rng_short(), before, "the random number after the choice")
    }
}

function check_sea_points() {
    test_invasion_points_clear()
    test_invasion_sea_point_set(3, 20, 20)
    test_invasion_sea_point_set(6, 22, 20)
    test_random_set_state(4660, RANDOM)
    let before = test_rng_short()
    for (want, start in fixed_array(3, 3, 3, 3, 6, 6, 6, 3), count()) {
        check_equal(test_invasion_sea_point_index(start), want, "the sea point from {start} on")
        check_equal(test_rng_short(), before, "the random number after the sea point")
    }
}

function check_landing_points() {
    test_invasion_points_clear()
    test_random_set_state(4951, RANDOM)
    check_equal(test_invasion_landing_index(), -1, "the landing without a point")
    check_equal(test_rng_short(), 4951, "the random number after no landing")
    for (x in fixed_array(10, -1, 12, 14)) {
        test_disembark_point_add(x, x < 0 ? -1 : 10)
    }
    let valid = fixed_array(0, 2, 3)
    for (i in range(64)) {
        let seed = 65537 + i * 7919
        test_random_set_state(seed, RANDOM)
        let random = next_random(seed) & 32767
        check_equal(test_invasion_landing_index(), valid[random % 3], "the landing point for the seed {seed}")
        check_equal(test_rng_short(), random, "the random number after the landing")
    }
}

function check_land_army() {
    test_invasion_points_clear()
    let points = fixed_array(test_invasion_land_point_place_open(0), test_invasion_land_point_place_open(1))
    for (random in fixed_array(1, 0)) {
        test_random_set_state(4096 + random, RANDOM)
        check_equal(test_start_land_invasion(EnemyType.barbarian, 8), points[random], "the place of the army {random}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    check_land_points([0, 1])
    check_land_points([1, 5, 6])
    check_land_points([3])
    check_land_points([0, 2, 3, 4, 6, 7])
    check_land_points([7])
    check_sea_points()
    check_landing_points()
    check_land_army()
}
