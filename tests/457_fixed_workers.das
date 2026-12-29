require tests/integral_test

// gameplay_change_fixed_workers: the workforce is gameplay_fixed_worker_percent of the plebs whatever their age;
// without it the workforce depends on the ages. The population advisor shows the workforce of the whole city.

let FIXED_WORKERS = "gameplay_change_fixed_workers"
let PERCENT = "gameplay_fixed_worker_percent"
let WINDOW = "advisor_population_window"
let AGES = 100
let CENSUS_PAGE = 1

function workers_of(plebs, patricians : int) : int {
    city_labor_calculate_workers(plebs, patricians)
    return city_labor_workers_available()
}

function workers_of_ages(first, after : int) : int {
    for (age in range(AGES)) {
        test_city_population_set_at_age(age, age >= first && age < after ? 50 : 0)
    }
    return workers_of(1000, 0)
}

function children_workers() : int {
    return workers_of_ages(0, 20)
}

function grown_workers() : int {
    return workers_of_ages(20, 50)
}

function check_advisor(percent : int; what : string) {
    show_advisor(Advisor.population)
    for (_ in range(3)) {
        if (test_window_ui_text(WINDOW, "title") != loc(55, CENSUS_PAGE)) {
            send_window_event(WINDOW, "next_graph")
        }
    }
    check_equal(test_window_list_draw_text(WINDOW, "info_lines_list", 1),
        "{loc("#TR_ADVISOR_PERCENT_IN_WORKFORCE")} {percent}", "the workforce line, {what}")
    ui_window_city_show()
    test_pump_frames(2)
}

[export]
function run_test() {
    test_ensure_city_session()
    set_feature(FIXED_WORKERS, true)
    game_feature_set(PERCENT, 38)
    check_equal(city_labor_calc_fixed_workers_available(1000), 380, "38% of 1000 plebs")
    check_equal(workers_of(1000, 250), 380, "the workers of 1000 plebs and 250 patricians")
    check_equal(city_population(), 0, "the people of an empty city")
    check_advisor(0, "an empty city")
    test_set_city_population(2000)
    check_advisor(19, "380 workers of 2000 people")

    game_feature_set(PERCENT, 40)
    check_equal(city_labor_calc_fixed_workers_available(1000), 400, "40% of 1000 plebs")
    check_equal(workers_of(1000, 0), 400, "the workers of 1000 plebs at 40%")

    game_feature_set(PERCENT, 38)
    check_equal(children_workers(), 380, "the fixed workers of a city of children")
    check_equal(grown_workers(), 380, "the fixed workers of a city of grown people")
    set_feature(FIXED_WORKERS, false)
    let children = children_workers()
    check_not_equal(grown_workers(), children, "the workers by age, grown people against children")
}
