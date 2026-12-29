require tests/integral_test

// OG figure_phrase_determine: the talkers without a phrase of their own speak about the city's problem (0..7, the
// advisor of the problem), "nothing to complain" (8) or nothing at all (9, city-life group); priests have a phrase
// per god; the advisor button opens the advisor of the phrase. The remake heuristics stay behind
// gameplay_change_walker_phrases_remake. A phrase is "group:phrase:file".

let REMAKE = "gameplay_change_walker_phrases_remake"
let HEALTH_PHRASE = "8:0:juggler_g01.wav"
let NOTHING_TO_COMPLAIN = "13:8:juggler_g09.wav"

function check_phrase(walker : int; want, what : string) {
    check_equal(test_figure_phrase(walker), want, what)
}

[export]
function run_test() {
    test_ensure_city_session()
    set_feature(REMAKE, false)
    test_city_problem_calm()
    let juggler = create_figure(FigureType.juggler)
    let physician = create_figure(FigureType.physician)
    let embalmer = create_figure(FigureType.embalmer)
    check_phrase(juggler, "13:9:juggler_g10.wav", "a juggler, calm")
    check_phrase(physician, "13:9:doctor_g10.wav", "a physician, calm")

    test_city_problem_set("health", 30)
    check_phrase(physician, "8:10:doctor_e01.wav", "a physician, sick city")
    check_equal(figure_phrase_advisor(physician), Advisor.health, "the advisor of the physician")
    test_city_problem_set("health", 25)
    check_phrase(embalmer, "8:10:embalmer_e01.wav", "an embalmer, sick city")

    // Only health weighs (8 of 14): the pick says the health problem, or "nothing to complain" on a calm weight.
    test_city_problem_set("health", 15)
    let said = test_figure_phrase(juggler)
    check(said == HEALTH_PHRASE || said == NOTHING_TO_COMPLAIN, "a juggler, sick city: {said}")
    check_equal(figure_phrase_has_other_problem(juggler), said == NOTHING_TO_COMPLAIN, "tell me more after {said}")

    test_city_problem_calm()
    let priest = create_figure(FigureType.priest)
    test_figure_set_home(priest, create_building(BuildingType.temple_ra))
    test_city_problem_set("kingdom", 10)
    check_phrase(priest, "5:11:priest_ra_e02.wav", "a priest of Ra, low kingdom rating")
    check_equal(figure_phrase_advisor(priest), Advisor.ratings, "the advisor of the priest")
    test_city_problem_set("kingdom", 100)
    check_phrase(priest, "13:9:priest_ra_g10.wav", "a priest of Ra, calm")

    set_feature(REMAKE, true)
    test_figure_phrase(physician)
    check_equal(figure_phrase_advisor(physician), Advisor.none, "the advisor in the remake")
}
