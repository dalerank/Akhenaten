require tests/integral_test

// OG figure_phrase_pick_city_problem: the random byte is masked with the sum of the weight shares (not taken
// modulo), a calm city has nothing to say (9), a pick on a calm weight is "nothing to complain" (8).
// OG window_figure_info_button_city_problem ("tell me more"): clears the current problem and moves to the last
// weight above the running best index, which is not always the heaviest problem.

let NOTHING_TO_SAY = 9

function check_pick(random, want : int; what : string) {
    check_equal(test_city_problem_pick(random), want, "the pick at {random}, {what} city")
}

[export]
function run_test() {
    test_ensure_city_session()

    // Weights 8,6,8,8,4,8,0,6 of 48: shares sum to 96, so only 0/32/64/96 can come up.
    set_city_problem(CRISIS_CITY)
    check_pick(0, 0, "crisis")
    check_pick(31, 0, "crisis")
    check_pick(32, 2, "crisis")
    check_pick(64, 4, "crisis")
    check_pick(127, 7, "crisis")

    // Weights 1,4,4,0,1,1,8,1 of 20: shares 5,20,20,0,5,5,40,5.
    set_city_problem(DEFENDED_CITY)
    check_pick(0, 8, "defended")
    check_pick(32, 2, "defended")
    check_pick(64, 6, "defended")
    check_pick(127, 8, "defended")

    set_city_problem(CALM_CITY)
    check_pick(0, NOTHING_TO_SAY, "calm")
    check_pick(64, NOTHING_TO_SAY, "calm")
    check_pick(127, NOTHING_TO_SAY, "calm")
    check(!test_city_problem_other_loaded(NOTHING_TO_SAY), "a calm city has no other problem")

    set_city_problem(CRISIS_CITY)
    check(test_city_problem_other_loaded(0), "a crisis city has another problem")
    var problem = 0
    for (want, press in fixed_array(7, 5, 4, 3, 2, 1, 1), count(1)) {
        problem = test_city_problem_next(problem)
        check_equal(problem, want, "the problem after {press} presses")
    }
}
