require tests/law

// OG building_figure.c spawn_service_walker: a courthouse sends a magistrate after 0, 1, 3, 7 or 15 days by worker %, one at
// a time. Without a magistrate outside it looks for workers while it covers less than 101 houses.

let MAGISTRATE = FigureType.magistrate
let SEEKER = FigureType.labor_seeker

struct SpawnDay {
    workers : int
    day : int
}

let SPAWN_DAYS = fixed_array(
    SpawnDay(workers = 10, day = 1),
    SpawnDay(workers = 8, day = 2),
    SpawnDay(workers = 5, day = 4),
    SpawnDay(workers = 3, day = 8),
    SpawnDay(workers = 1, day = 16)
)

function clear_walkers(court : LawPost; workers : int) {
    city_remove_figures(int(MAGISTRATE))
    remove_walkers(SEEKER)
    test_building_set_workers(court.building, workers)
}

function day_of_magistrate(court : LawPost; workers : int) : int {
    clear_walkers(court, workers)
    building_at(court.building).figure_spawn_delay = 0
    for (day in range(1, 41)) {
        test_building_spawn_figure(court.building)
        if (test_count_figures(MAGISTRATE) > 0) {
            return day
        }
    }
    return 0
}

function count_seekers(court : LawPost; houses : int) : int {
    clear_walkers(court, 0)
    test_building_set_houses_covered(court.building, houses)
    test_building_spawn_figure(court.building)
    return test_count_figures(SEEKER)
}

[export]
function run_test() {
    set_feature("gameplay_change_global_labour", false)
    set_feature("gameplay_enhanced_walker_spawn_boost", false)
    let court = start_law_post(BuildingType.courthouse, MAGISTRATE, 10)
    test_set_city_population(500)
    for (row in SPAWN_DAYS) {
        check_equal(day_of_magistrate(court, row.workers), row.day, "the day of the magistrate with {row.workers} workers")
    }
    check(count_seekers(court, 100) > 0, "a labor seeker with 100 houses")
    check_equal(count_seekers(court, 101), 0, "labor seekers with 101 houses")
    check_equal(test_count_figures(MAGISTRATE), 0, "magistrates without workers")

    check_equal(day_of_magistrate(court, 10), 1, "the day of the magistrate with all workers")
    let magistrate = test_building_figure_id(court.building, int(BuildingSlot.service))
    check(magistrate != 0, "a magistrate in the service slot")
    check_equal(figure_get_type(magistrate), int(MAGISTRATE), "the walker in the service slot")
    check_law_action(magistrate, LawAction.created, "the first action of the magistrate")
    test_building_set_houses_covered(court.building, 0)
    for (_ in range(10)) {
        test_building_spawn_figure(court.building)
    }
    check_equal(test_count_figures(MAGISTRATE), 1, "magistrates at a time")
    check_equal(test_count_figures(SEEKER), 0, "labor seekers while the magistrate is out")
}
