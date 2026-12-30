require tests/integral_test

let SPAWN_BOOST = "gameplay_enhanced_walker_spawn_boost"
let MOVE_BOOST = "gameplay_enhanced_walker_move_boost"
let STAFF = 6

let WORKERS = fixed_array(6, 5, 3, 2, 1, 0)
let DAYS = fixed_array(0, 1, 3, 7, 15, -1)
let BOOSTED_DAYS = fixed_array(0, 0, 1, 3, 7, -1)

function check_days(house, workers, days, boosted : int) {
    test_building_set_workers(house, workers)
    set_feature(SPAWN_BOOST, false)
    check_equal(test_building_figure_spawn_timer(house), days, "days between walkers with {workers} workers")
    set_feature(SPAWN_BOOST, true)
    check_equal(test_building_figure_spawn_timer(house), boosted, "days between walkers with {workers} workers, boosted")
}

function speeds(walker : int) : int2 {
    set_feature(MOVE_BOOST, false)
    let speed = test_figure_apply_params_speed(walker)
    set_feature(MOVE_BOOST, true)
    return int2(speed, test_figure_apply_params_speed(walker))
}

[export]
function run_test() {
    test_ensure_city_session()
    check(!game_feature_default_bool(SPAWN_BOOST), "the spawn boost is off by default")
    check(!game_feature_default_bool(MOVE_BOOST), "the move boost is off by default")
    let house = create_building(BuildingType.firehouse, map_center())
    check_equal(building_at(house).max_workers, STAFF, "the staff of a firehouse")
    for (workers, days, boosted in WORKERS, DAYS, BOOSTED_DAYS) {
        check_days(house, workers, days, boosted)
    }
    set_feature(SPAWN_BOOST, false)

    let citizen = speeds(create_figure(FigureType.labor_seeker, map_center() + int2(2, 0)))
    check(citizen.x >= 1, "the speed of a citizen, {citizen.x}")
    check_equal(citizen.y, citizen.x + 1, "the speed of a citizen, boosted")
    let animal = speeds(create_figure(FigureType.hyena, map_center() + int2(3, 0)))
    check_equal(animal.y, animal.x, "the speed of a hyena, boosted")

    for (boost, ticks in fixed_array(false, true), fixed_array(30, 10)) {
        set_feature(MOVE_BOOST, boost)
        check_equal(test_cartpusher_destination_wait_threshold(), ticks, "the wait at the destination, boost {boost}")
        check_equal(test_building_create_cartpusher_wait_ticks(house), ticks, "the wait of a new cart, boost {boost}")
        test_figure_kill(test_building_figure_id(house, int(BuildingSlot.cartpusher)))
    }
}
